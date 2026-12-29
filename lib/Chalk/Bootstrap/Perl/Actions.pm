# ABOUTME: Semantic actions for Perl grammar that build Perl IR nodes from parse results.
# ABOUTME: One method per grammar rule, constructing ClassInfo/MethodInfo/SubInfo/etc.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Bootstrap::Semiring::SemanticAction;
use Chalk::IR::NodeFactory;
use Chalk::IR::Node::VarDecl;
use Chalk::IR::Node::ListAssign;
use Chalk::IR::Node::BinOp;
use Chalk::IR::Node::UnaryOp;
use Chalk::IR::Node::Call;
use Chalk::IR::Node::Assign;
use Chalk::IR::Node::CompoundAssign;
use Chalk::IR::Node::RegexSubst;
use Chalk::IR::Node::If;
use Chalk::IR::Node::Loop;
use Chalk::IR::Node::TryCatch;
use Chalk::IR::Node::Subscript;
use Chalk::IR::Node::PostfixDeref;
use Chalk::IR::Node::Return;
use Chalk::IR::Node::Unwind;
use Chalk::IR::Node::TernaryExpr;
use Chalk::IR::Node::ExpressionList;
use Chalk::IR::UseInfo;
use Chalk::IR::ClassInfo;
use Chalk::IR::FieldInfo;
use Chalk::IR::MethodInfo;
use Chalk::IR::SubInfo;
use Chalk::Grammar::Perl::KeywordTable;
use Chalk::IR::Graph;
use Chalk::IR::NodeFactory;
use Chalk::IR::Program;

use Chalk::Scheduler::EagerPinning::Loop;
use Chalk::Scheduler::EagerPinning::If;
use Chalk::Scheduler::EagerPinning::TryCatch;

use Chalk::Bootstrap::Bindings;

# A CLASS'S OWN LEXICALS (`my` at class level), by name: the parser's to keep,
# by class -- the MOP records the declarations, opaque to it, and depends on
# nothing above it (t/bootstrap/mop-depends-on-nothing.t).
my %CLASS_BINDINGS;

# Builtin keyword sets used by StatementItem
my %LIST_BUILTINS = map { $_ => 1 } qw(push unshift pop shift splice print say warn sort reverse chomp chop);

# Operator-to-typed-node translation tables used by BinaryExpression
my %BINOP_MAP = (
    '+'   => 'Add',        '-'   => 'Subtract',  '*'   => 'Multiply',
    '/'   => 'Divide',     '%'   => 'Modulo',     '**'  => 'Power',
    '.'   => 'Concat',
    '=='  => 'NumEq',      '!='  => 'NumNe',      '<'   => 'NumLt',
    '>'   => 'NumGt',      '<='  => 'NumLe',      '>='  => 'NumGe',
    '<=>' => 'NumCmp',
    'eq'  => 'StrEq',      'ne'  => 'StrNe',      'lt'  => 'StrLt',
    'gt'  => 'StrGt',      'le'  => 'StrLe',      'ge'  => 'StrGe',
    'cmp' => 'StrCmp',
    '&&'  => 'And',        '||'  => 'Or',
    'and' => 'And',        'or'  => 'Or',
    '&'   => 'BitAnd',     '|'   => 'BitOr',      '^'   => 'BitXor',
    '&.'  => 'BitAnd',     '|.'  => 'BitOr',      '^.'  => 'BitXor',
    '^^'  => 'Xor',
    '<<'  => 'LeftShift',  '>>'  => 'RightShift',
    '='   => 'Assign',
    'x'   => 'Repeat',
    '=~'  => 'Match',      '!~'  => 'NotMatch',
    '//'  => 'DefinedOr',
    'xor' => 'Xor',
    '..'  => 'Range',
    # '...' in binary-expression context is the flip-flop range operator, not
    # the yada-yada placeholder (which is a bare statement, not a binary op).
    # Both '..' and '...' produce Range nodes; the '..' vs '...' semantic
    # distinction (lazy flip-flop vs eager range) is elided in the IR for now.
    '...' => 'Range',
    'isa' => 'IsaOp',
);

my %UNOP_MAP = (
    '!'       => 'Not',
    'not'     => 'Not',
    '-'       => 'Negate',
    '~'       => 'Complement',
    'defined' => 'Defined',
    '+'       => 'UnaryPlus',
    '\\'      => 'Ref',
);

# The logical operators a statement can be (`A or B;`): evaluated for their
# operands' effects, they go on the control chain as the statement.
my %SHORT_CIRCUIT_STATEMENT_OPS = map { $_ => 1 } qw(And Or DefinedOr Xor);

class Chalk::Bootstrap::Perl::Actions {
    # class_bindings($mop_class) -> the bindings of a class's own lexicals.
    sub class_bindings ($cls) { return $CLASS_BINDINGS{ refaddr($cls) } // Chalk::Bootstrap::Bindings->new }

    # declare_class_lexical($mop_class, $decl): a class-level `my`, of one
    # (VarDecl) or a list (ListAssign) -- recorded on the class (in order,
    # opaque to it), its names bound here (an undef placeholder is none).
    sub declare_class_lexical ($cls, $decl) {
        $cls->declare_class_scope_var($decl);
        for my $name ( $decl isa Chalk::IR::Node::ListAssign ? $decl->names()->@* : $decl->name ) {
            next if ( $name->const_type() // '' ) eq 'undef';
            $CLASS_BINDINGS{ refaddr($cls) } = class_bindings($cls)->define( $name->value, $decl );
        }
        return $decl;
    }

    field $factory;
    field $typed;

    # The parser of one Expression, for the code inside a double-quoted
    # string (`"$x[$i - 1]"`): a code ref from the source text to its IR
    # node (undef when it is no Expression). Whoever builds the parser over
    # these actions installs it; without one, such a string is refused.
    field $expression_parser;
    method set_expression_parser($code) { $expression_parser = $code; return }

    # Block control-chain rebuild toggle (Phase 2 Step A). The rebuild
    # (in Block) re-threads each side-effect node's control input in source
    # order. It is retained as a safety net while during-parse control_head
    # threading is validated. Tests disable it to prove the threading builds
    # the chain on its own; production leaves it enabled.
    my $_control_rebuild_enabled = true;
    sub disable_control_rebuild ($) { $_control_rebuild_enabled = false }
    sub enable_control_rebuild  ($) { $_control_rebuild_enabled = true }
    sub control_rebuild_enabled ($) { $_control_rebuild_enabled }

    ADJUST {
        # Phase 7d Step 3: $factory and $typed both point at the same
        # per-Actions typed factory. The Bootstrap singleton is no
        # longer consulted by production action methods. With Step 1
        # injecting $typed into SemanticAction's _one_ctx, every code
        # path (action $factory, action $typed, $ctx->factory) sees
        # the SAME factory instance. This is the unification fix the
        # Earley identity audit recommended.
        $typed   = Chalk::IR::NodeFactory->new();
        $factory = $typed;
        Chalk::Bootstrap::Semiring::SemanticAction::set_factory($typed);
    }

    # Helper: thread a statement-position side-effect node's control input from
    # the during-parse control_head at construction, mirroring how VarDecl/
    # Return/Unwind consume `$ctx->control_head // make('Start')`. These nodes
    # carry control in the hash-excluded control_in field (set via the late-
    # binding set_control_in), not inputs[0]. The Block control-chain rebuild
    # still re-threads each node in source order as the source of truth; this
    # only makes the action consume whatever control_head IS present at fire
    # time, so the node is correct without the rebuild where control_head is
    # already correct (and a no-op rewrite where the rebuild agrees). Skip when
    # the node already carries control_in.
    my sub _thread_control_head($ctx, $node, $factory) {
        return $node unless blessed($node) && $node->can('set_control_in');
        return $node if defined $node->control_in;
        $node->set_control_in($ctx->control_head // $factory->make('Start'));
        return $node;
    }

    # Find the control_head that was active BEFORE a hoisted init VarDecl in a
    # C-style for-loop clobbered it via update_control_head. Walks the full
    # Context multiply tree (including unfocused intermediate multiply nodes,
    # which walk_all/leaves skip) looking for the binary multiply node where
    # the right child's control_head == $init_node (by refaddr). When found,
    # the left child carries the pre-init predecessor control_head. Returns
    # undef when not found (init.control_in is already correct as Start, or
    # there was no hoisted VarDecl).
    my sub _find_pre_init_control_head($ctx, $init_node) {
        return undef unless defined $init_node;
        my @stack = ($ctx);
        while (@stack) {
            my $node = pop @stack;
            my $children = $node->children();
            next unless defined $children && $children->@* == 2;
            my ($left, $right) = $children->@*;
            my $rch = $right->control_head();
            if (defined $rch && refaddr($rch) == refaddr($init_node)) {
                return $left->control_head();
            }
            push @stack, $left, $right;
        }
        return undef;
    }

    # Helper: collect all leaves with defined IR focuses (Constructor or Constant nodes)
    my sub _collect_ir_leaves($ctx) {
        my @results;
        for my $leaf ($ctx->leaves()) {
            my $focus = $leaf->extract();
            if (defined $focus) {
                push @results, $leaf;
            }
        }
        return @results;
    }

    # Helper: collect focus values from IR leaves
    my sub _collect_ir_values($ctx) {
        return map { $_->extract() } _collect_ir_leaves($ctx);
    }

    # Helper: find first Constant node in leaves
    my sub _find_constant($ctx) {
        for my $leaf (_collect_ir_leaves($ctx)) {
            my $focus = $leaf->extract();
            if ($focus isa Chalk::IR::Node::Constant) {
                return $focus;
            }
        }
        return undef;
    }

    # Helper: collect all Constant nodes from leaves
    my sub _collect_constants($ctx) {
        my @results;
        for my $leaf (_collect_ir_leaves($ctx)) {
            my $focus = $leaf->extract();
            if ($focus isa Chalk::IR::Node::Constant) {
                push @results, $focus;
            }
        }
        return @results;
    }

    # Helper: make a Constant IR node
    my sub _make_const($factory, $value) {
        return $factory->make('Constant', const_type => 'string', value => $value);
    }

    # A variable named in a double-quoted string: a `variable` Constant.
    my sub _make_var_const($factory, $name) {
        return $factory->make('Constant', const_type => 'variable', value => $name);
    }

    # The variable Constant a declaration names, from what a Variable action
    # returned: the Constant itself, or -- where the scope already bound the
    # name -- that binding's name. undef for anything else.
    my sub _declared_name_const($factory, $node) {
        return undef unless blessed($node);
        if ($node isa Chalk::IR::Node::Constant) {
            my $v = $node->value();
            return defined $v && $v =~ /^[\$\@\%]/ ? $node : undef;
        }
        if ($node isa Chalk::IR::Node::VarDecl) {
            return $node->name();
        }
        return undef;
    }

    # The keyword literal `undef`, `true` or `false`. The value keeps the
    # keyword's spelling; the const_type says it is not a string.
    my sub _make_keyword_const($factory, $word) {
        return $factory->make('Constant',
            const_type => $word eq 'undef' ? 'undef' : 'bool', value => $word);
    }

    # The MOP::Sub `signature` option for a parsed sub. A sub without a
    # signature gets the record the producer's wire gives one (B::SoN
    # _cv_signature): `implicit`, one slurpy @_. A declared signature's
    # record (its mandatory/optional counts) is not built by this parser,
    # so none is passed and its `params` stand for it.
    my sub _signature_opt($sub_info) {
        return () if $sub_info->has_signature;
        return (signature => {
            kind      => 'implicit',
            mandatory => 0,
            optional  => 0,
            slurpy    => '@',
            params    => [ { index => 0, name => '@_', sigil => '@' } ],
        });
    }

    # Helper: extract statement arrayref from a Block focus.
    # Block's new (Phase 3a-migration) focus is a hashref { stmts, graph, type }.
    # Legacy callers received an arrayref; this helper normalizes both shapes
    # so downstream actions can work with a uniform list of body statements.
    my sub _block_stmts($focus) {
        if (ref($focus) eq 'HASH' && exists $focus->{stmts}) {
            return $focus->{stmts};
        }
        if (ref($focus) eq 'ARRAY') {
            return $focus;
        }
        return undef;
    }

    # Helper: classify an IR value node into a Chalk type name for Block's
    # exit-type-union computation. Maps Constant.const_type for literals;
    # everything else defaults to 'Unknown'.
    #
    # Note: NumericLiteral currently produces Constants with const_type
    # 'string' (the literal text is preserved). Inspect the value to
    # distinguish numeric literals from quoted strings until NumericLiteral
    # is updated to tag them as 'integer'/'float'.
    my sub _classify_value_type($node) {
        return 'Unknown' unless defined $node && blessed($node);
        if ($node isa Chalk::IR::Node::Constant) {
            my $ct = $node->const_type();
            return 'Int'   if $ct eq 'integer' || $ct eq 'number';
            return 'Num'   if $ct eq 'float';
            return 'Regex' if $ct eq 'regex';
            if ($ct eq 'string') {
                my $v = $node->value();
                if (defined $v) {
                    return 'Int' if $v =~ /^[+-]?\d+$/;
                    return 'Num' if $v =~ /^[+-]?\d*\.\d+(?:[eE][+-]?\d+)?$/
                        || $v =~ /^[+-]?\d+[eE][+-]?\d+$/;
                }
                return 'Str';
            }
            return 'Unknown';
        }
        return 'Unknown';
    }

    # Helper: get the lexical bindings from a Context.
    # Reads the $bindings field directly; returns undef if none is set.
    my sub _ctx_scope($ctx) {
        return $ctx->bindings;
    }

    # Helper: resolve a variable name from scope, creating a Phi if needed.
    # Returns the resolved IR node if the variable is in scope (regular or sentinel),
    # or undef if no scope is active or the variable is not bound.
    # When a sentinel is resolved to a Phi, updates the scope via update_scope.
    my sub _resolve_from_scope($ctx, $sa, $var_name, $factory) {
        return undef unless defined $sa;
        my $scope = _ctx_scope($ctx);
        return undef unless defined $scope;
        my ($value, $new_scope) = $scope->resolve_sentinel($var_name, $factory);
        return undef unless defined $value;
        if ($new_scope) {
            $sa->update_scope($new_scope);
        }
        return $value;
    }

    # §2 Program ::= _ StatementList? _
    # Collects all statement-level IR nodes into Chalk::IR::Program.
    # Loop-carried Phi nodes are created eagerly in ForeachStatement,
    # WhileStatement, and ExpressionStatement (postfix loops) — not here.
    method Program($ctx) {
        my @stmts;
        for my $val (_collect_ir_values($ctx)) {
            if (ref($val) eq 'ARRAY') {
                # StatementList returns arrayref
                push @stmts, $val->@*;
            } elsif ($val isa Chalk::IR::Node
                     || $val isa Chalk::IR::UseInfo
                     || $val isa Chalk::IR::ClassInfo
                     || $val isa Chalk::IR::FieldInfo
                     || $val isa Chalk::IR::MethodInfo
                     || $val isa Chalk::IR::SubInfo) {
                push @stmts, $val;
            }
        }
        # `class NAME;` takes what follows it, up to the next one.
        my ( @outer, $open );
        for my $stmt (@stmts) {
            if ( $stmt isa Chalk::IR::ClassInfo && $stmt->is_statement ) { push @outer, $open = [ $stmt, [] ] }
            elsif ($open) { push $open->[1]->@*, $stmt }
            else          { push @outer, $stmt }
        }
        @stmts = map { ref $_ eq 'ARRAY' ? $self->_class_of( $ctx, $_->[0]->name, $_->[0]->parent, $_->[1]->@* ) : $_ } @outer;

        # Partition statements into Program metadata categories
        my @use_decls;
        my @classes;
        my @top_level_subs;
        my @other_stmts;

        for my $stmt (@stmts) {
            if ($stmt isa Chalk::IR::UseInfo) {
                push @use_decls, $stmt;
            } elsif ($stmt isa Chalk::IR::ClassInfo) {
                push @classes, $stmt;
            } elsif ($stmt isa Chalk::IR::SubInfo) {
                push @top_level_subs, $stmt;
            } else {
                # Bare computation nodes — present in test snippets and
                # expression-only programs; empty for well-formed .pm files.
                push @other_stmts, $stmt;
            }
        }

        # Register top-level subs on the MOP's main class.
        # These are SubInfo objects that appear at program scope (not inside a ClassBlock).
        # ClassBlock separately registers in-class subs on the declared class.
        # Program completes again at each statement boundary (and once per
        # reading), so `main` is declared afresh here: what the last
        # completion -- the whole file -- holds is what main holds, each sub
        # once. A statement outside any sub, and a lexical (`my sub`), is
        # recorded in order as a statement of main's.
        my $mop = $ctx->mop;
        if (defined $mop && !$mop->is_sealed) {
            my $main = $mop->declare_class('main');
            for my $use (@use_decls) {
                $main->declare_import($use->name(),
                    args    => [$use->args->@*],
                    keyword => $use->keyword(),
                );
            }
            for my $stmt (@stmts) {
                if ($stmt isa Chalk::IR::SubInfo && $stmt->scope() eq 'package') {
                    $main->declare_sub($stmt->name(),
                        params => $stmt->params(),
                        _signature_opt($stmt),
                        body   => $stmt->body(),
                        # (its body: the parser's graph, else an empty one -- the MOP makes none)
                        graph  => $stmt->graph() // Chalk::IR::Graph->new,
                    );
                } elsif (!($stmt isa Chalk::IR::UseInfo || $stmt isa Chalk::IR::ClassInfo)) {
                    $main->declare_statement($stmt);
                }
            }
        }

        return Chalk::IR::Program->new(
            use_decls      => \@use_decls,
            classes        => \@classes,
            top_level_subs => \@top_level_subs,
            other_stmts    => \@other_stmts,
        );
    }

    # §2 StatementList ::= StatementItem | StatementList _ StatementItem
    # Collects all statement IR nodes into an arrayref
    method StatementList($ctx) {
        my @stmts;
        for my $val (_collect_ir_values($ctx)) {
            if (ref($val) eq 'ARRAY') {
                # Nested StatementList result — flatten
                push @stmts, $val->@*;
            } elsif ($val isa Chalk::IR::Node
                     || $val isa Chalk::IR::UseInfo
                     || $val isa Chalk::IR::ClassInfo
                     || $val isa Chalk::IR::FieldInfo
                     || $val isa Chalk::IR::MethodInfo
                     || $val isa Chalk::IR::SubInfo
                     || (ref($val) eq 'HASH' && (exists $val->{__adjust_body} || exists $val->{__phaser_block}))) {
                push @stmts, $val;
            }
        }
        return \@stmts;
    }

    # §2 StatementItem — collect all IR values for fixup in StatementList/Block.
    # When an ExpressionList node arrives at statement context and its first
    # item is a bare list-builtin call, the remaining items are the call's
    # arguments — merge them into that call rather than emitting N siblings.
    # This is the statement-level "reification" that prevents fragmentation
    # of `push @arr, EXPR` into separate IR nodes.
    #
    # Lateral-seed channel: for side-effect nodes that advance the control
    # chain (Call/Assign/CompoundAssign/RegexSubst/TryCatch), publish
    # update_control_head after threading so the next StatementItem
    # prediction is seeded with this node as the predecessor. VarDecl and
    # IfStatement/LoopStatement already call update_control_head in their
    # own actions; Return/Unwind terminate the chain and must not advance it.
    method StatementItem($ctx) {
        my @values = _collect_ir_values($ctx);
        my @ir_nodes;
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        for my $val (@values) {
            if ($val isa Chalk::IR::Node::ExpressionList) {
                # Reify: check if items[0] is a bare list-builtin call
                my $items = $val->items();
                my $first = $items->[0];
                if (defined $first
                        && $first isa Chalk::IR::Node::Call
                        && $first->dispatch_kind() eq 'builtin'
                        && !$first->paren_form()
                        && $LIST_BUILTINS{$first->name()}) {
                    # Merge remaining items into the list-builtin's args
                    my @merged_args = ($first->inputs()->[1]->@*, $items->@[1..$items->$#*]);
                    my $name_node = $first->inputs()->[0];
                    my $merged_call = $ctx->factory->make('Call',
                        dispatch_kind => 'builtin',
                        name          => $name_node->value(),
                        paren_form    => false,
                        inputs        => [$name_node, \@merged_args],
                    );
                    my $threaded = _thread_control_head($ctx, $merged_call, $factory);
                    push @ir_nodes, $threaded;
                    # Advance control_head so the next statement sees this call.
                    $sa->update_control_head($threaded) if defined $sa;
                } else {
                    # No list-builtin merge — push each item as its own statement
                    push @ir_nodes, $items->@*;
                }
            } elsif ($val isa Chalk::IR::Node
                    || $val isa Chalk::IR::UseInfo
                    || $val isa Chalk::IR::ClassInfo
                    || $val isa Chalk::IR::FieldInfo
                    || $val isa Chalk::IR::MethodInfo
                    || $val isa Chalk::IR::SubInfo
                    || (ref($val) eq 'HASH' && (exists $val->{__adjust_body} || exists $val->{__phaser_block}))) {
                # Thread control_in onto IR nodes arriving at statement boundary.
                # VarDecl/Return/Unwind set control_in at construction; the guard
                # inside _thread_control_head skips them. Non-Node values (UseInfo,
                # ClassInfo, etc.) are not IR control carriers and are pushed as-is.
                my $node_to_push = ($val isa Chalk::IR::Node)
                    ? _thread_control_head($ctx, $val, $factory)
                    : $val;
                push @ir_nodes, $node_to_push;
                # For side-effect nodes that advance the control chain, publish
                # update_control_head so the next statement's lateral seed carries
                # this node as the predecessor. Skip Return/Unwind (chain terminals),
                # If/Loop (they publish the Region in their own actions), and
                # VarDecl (already published in its own action).
                if (defined $sa && $node_to_push isa Chalk::IR::Node
                        && !($node_to_push isa Chalk::IR::Node::Return)
                        && !($node_to_push isa Chalk::IR::Node::Unwind)
                        && !($node_to_push isa Chalk::IR::Node::If)
                        && !($node_to_push isa Chalk::IR::Node::Loop)
                        && !($node_to_push isa Chalk::IR::Node::VarDecl)
                        && !($node_to_push isa Chalk::IR::Node::ListAssign)) {
                    $sa->update_control_head($node_to_push);
                }
            }
        }
        # Single value — return directly
        return $ir_nodes[0] if @ir_nodes == 1;
        # Multiple values — return as arrayref for StatementList to flatten
        return \@ir_nodes if @ir_nodes > 1;
        return undef;
    }

    # §3 SimpleStatement — transparent pass-through
    # §3 ReturnStatement ::= /return\b/ WS Expression | /return\b/
    method ReturnStatement($ctx) {
        my @values = _collect_ir_values($ctx);
        # First IR value is the return expression (if present).
        # Skip the bare 'return' keyword Constant — take the first non-keyword node.
        my $value;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node
                    && !($val isa Chalk::IR::Node::Constant
                         && defined $val->value()
                         && $val->value() eq 'return')) {
                $value = $val;
                last;
            }
            # `return (1, 2)`: a parenthesized list is an arrayref of its
            # items -- the list, never nothing.
            if (ref($val) eq 'ARRAY') {
                $value = $ctx->factory->make('ExpressionList', inputs => [[$val->@*]]);
                last;
            }
        }
        # `return LIST`: one item is that item (an ExpressionList of one
        # is how the grammar spells it).
        if ($value isa Chalk::IR::Node::ExpressionList) {
            my @items = $value->items()->@*;
            $value = @items == 1 ? $items[0] : $value;
            $value = $ctx->factory->make('ExpressionList', inputs => [[]]) if !@items;
        }
        # Retrieve the current control token from scope for CFG edge.
        # Fall back to a fresh Start node when no scope is available
        # (e.g., in tests or early-parse contexts without scope tracking).
        my $control = $ctx->control_head // $factory->make('Start');
        # A bare `return` is the empty list: nothing in list context, undef
        # only to a scalar caller -- the producer's `valueless` Return.
        my $ret = $factory->make_cfg('Return',
            inputs    => [$value // _make_keyword_const($factory, 'undef')],
            valueless => !defined $value,
        );
        $ret->set_control_in($control);
        return $ret;
    }

    method SimpleStatement($ctx) {
        # ExpressionStatement WS PostfixModifier, ReturnStatement WS
        # PostfixModifier: the statement is the modifier's body. A Return left
        # out of it was dropped, and `return X unless C` became an empty if.
        my ($body_leaf, $postfix_leaf);
        for my $leaf (_collect_ir_leaves($ctx)) {
            my $rule = $leaf->rule() // '';
            $body_leaf    = $leaf
                if $rule eq 'ExpressionStatement' || $rule eq 'ReturnStatement';
            $postfix_leaf = $leaf if $rule eq 'PostfixModifier';
        }
        if (defined $body_leaf && defined $postfix_leaf
                && $body_leaf->extract() isa Chalk::IR::Node) {
            return $self->_wire_postfix_body($ctx, $postfix_leaf, $body_leaf->extract());
        }

        my @values = _collect_ir_values($ctx);
        my @ir_nodes;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node
                    || $val isa Chalk::IR::UseInfo
                    || $val isa Chalk::IR::MethodInfo
                    || $val isa Chalk::IR::SubInfo) {
                push @ir_nodes, $val;
            }
        }
        return $ir_nodes[0] if @ir_nodes == 1;
        return \@ir_nodes if @ir_nodes > 1;
        return undef;
    }

    # §3 CompoundStatement — transparent pass-through
    # Alts 11-14 are `LoopLabel _ <loop or Block>`: the label goes on the
    # Loop the statement built, the name a next/last/redo LABEL jumps to.
    method CompoundStatement($ctx) {
        my @values = _collect_ir_values($ctx);
        my ($label) = ($ctx->scanned_text() // '') =~ /\A\s*([a-zA-Z_]\w*)\s*:(?!:)/;
        if (defined $label) {
            # (a C-style for with an init is [init, Loop]: the init runs
            # before the loop, so the label stays on the Loop)
            my ($loop) = grep { $_ isa Chalk::IR::Node::Loop }
                map { ref($_) eq 'ARRAY' ? $_->@* : $_ } @values;
            die "GAP: a label on a bare block ($label: { ... }) has no IR (no loop-once block to carry it)\n"
                unless defined $loop;
            $loop->set_label($label);
        }
        for my $val (@values) {
            return $val if $val isa Chalk::IR::Node;
        }
        return undef;
    }

    # A postfix-modified statement (`EXPR if COND`, `EXPR for LIST`): the
    # PostfixModifier built the If/Loop; wire the statement in as its body
    # and return the modifier's node. The structural cfg data (loop, if_node)
    # is on the PostfixModifier leaf's annotations -- _mul_ctx does not
    # propagate individual annotation keys through the multiply chain.
    method _wire_postfix_body($ctx, $postfix_leaf, $body_expr) {
        my $postfix_node = $postfix_leaf->extract();
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            my $ann = $postfix_leaf->annotations();
            if (defined $ann && (defined $ann->{loop} || defined $ann->{if_node})) {
                my $scope = _ctx_scope($ctx);
                if (defined $ann->{loop}) {
                    # Collect post-body scope bindings for Phi backedge wiring.
                    # Walk leaves of this context to find any scope updates
                    # that occurred while parsing the body expression.
                    my $loop = $ann->{loop};
                    my %body_final_bindings;
                    for my $leaf (_collect_ir_leaves($ctx)) {
                        my $leaf_scope = _ctx_scope($leaf);
                        if (defined $leaf_scope) {
                            for my $name ($leaf_scope->variable_names()) {
                                my $binding = $leaf_scope->lookup($name);
                                $body_final_bindings{$name} = $binding if defined $binding;
                            }
                        }
                    }

                    # Create Phi nodes for loop-carried variables directly here.
                    # Postfix loops have no iterator variable, so pass undef.
                    my $new_scope = $scope;
                    if (defined $scope) {
                        $new_scope = $scope->merge_for_loop(
                            \%body_final_bindings, $loop, $factory, undef,
                        );
                    }
                    $sa->update_scope($new_scope) if defined $new_scope;
                    $sa->update_annotations({ body_stmts => [$body_expr] });
                    # Phase 1 mig 6: refine the Loop's schedule_data
                    # with the postfix body expression. PostfixModifier
                    # initialized schedule_data with empty body_stmts.
                    $loop->set_schedule_data(
                        Chalk::Scheduler::EagerPinning::Loop->new(
                            node       => $loop,
                            body_stmts => [$body_expr],
                        )
                    );
                } elsif (defined $ann->{if_node}) {
                    # Detect loop jump keywords (next/last) as body:
                    # set loop_jump marker instead of then_stmts so
                    # targets emit 'next if/unless' instead of 'if { next }'.
                    # NOTE: The If CFG node lives in annotation metadata
                    # (keyed by the IR node's refaddr), not directly in
                    # body_stmts. _build_cfg_lookup resolves this at codegen
                    # time. Future GCM/DCE passes that walk only the IR tree
                    # (not annotations) will need to be extended to see it.
                    if ($body_expr isa Chalk::IR::Node::Constant
                            && defined $body_expr->value()
                            && ($body_expr->value() eq 'next'
                                || $body_expr->value() eq 'last')) {
                        $sa->update_annotations({ loop_jump => $body_expr->value() });
                        # Phase 1 migration 2: mirror the loop_jump
                        # annotation onto the If's schedule_data so
                        # the scheduler can detect the shortcut from
                        # the IR alone. Context annotation kept alive
                        # until Phase 5 cutover.
                        my $if_node = $ann->{if_node};
                        $if_node->set_schedule_data(
                            Chalk::Scheduler::EagerPinning::If->new(
                                node         => $if_node,
                                is_loop_jump => $body_expr->value(),
                            )
                        );
                    } else {
                        $sa->update_annotations({ then_stmts => [$body_expr] });
                        # Phase 1 migration 5: refine the If's
                        # schedule_data with the postfix body
                        # expression in then_stmts. The PostfixModifier
                        # action initialized schedule_data with
                        # empty then_stmts; we override now that the
                        # body is known.
                        my $if_node = $ann->{if_node};
                        $if_node->set_schedule_data(
                            Chalk::Scheduler::EagerPinning::If->new(
                                node       => $if_node,
                                then_stmts => [$body_expr],
                            )
                        );
                    }
                }
            }
        }
        return $postfix_node;
    }

    # §4 ExpressionStatement — transparent pass-through. A postfix-modified
    # expression statement is SimpleStatement's (see _wire_postfix_body).
    method ExpressionStatement($ctx) {
        my @ir_nodes = grep { $_ isa Chalk::IR::Node } _collect_ir_values($ctx);
        return $ir_nodes[0] if @ir_nodes == 1;
        return \@ir_nodes if @ir_nodes > 1;
        return undef;
    }

    # §7 UseDeclaration ::= /(?:use|no)\b/ WS ModuleName
    #                      | /(?:use|no)\b/ WS ModuleName WS ImportList
    method UseDeclaration($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $module_name;
        my $import_args;
        my $keyword = 'use';

        # Extract keyword from the scanned text (first word is 'use' or 'no')
        my $text = $ctx->scanned_text();
        if ($text =~ /^\s*no\b/) {
            $keyword = 'no';
        }

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if (defined $rule && $rule eq 'ModuleName'
                    && $focus isa Chalk::IR::Node::Constant) {
                $module_name = $focus;
            } elsif (defined $rule && $rule eq 'ImportList'
                    && ref($focus) eq 'ARRAY') {
                $import_args = $focus;
            }
        }

        # If no module name found from ModuleName rule, look for any Constant
        if (!defined $module_name) {
            $module_name = _find_constant($ctx);
        }

        my $name_str = defined $module_name ? $module_name->value() : '';

        return Chalk::IR::UseInfo->new(
            name    => $name_str,
            args    => $import_args // [],
            keyword => $keyword,
        );
    }

    # §7 ModuleName ::= QualifiedIdentifier | Version | QualifiedIdentifier WS Version
    # Returns a Constant with the module name
    method ModuleName($ctx) {
        # Collect all text from scanned terminals
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        return _make_const($factory, $text);
    }

    # §7 ImportList ::= ExpressionList
    # Returns arrayref of Constant nodes for import arguments
    method ImportList($ctx) {
        my @values = _collect_ir_values($ctx);
        my @imports;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node::ExpressionList) {
                push @imports, $val->items()->@*;
            } elsif (ref($val) eq 'ARRAY') {
                push @imports, $val->@*;
            } elsif ($val isa Chalk::IR::Node) {
                push @imports, $val;
            }
        }
        return \@imports;
    }

    # §9 ClassBlock ::= /class\b/ WS QualifiedIdentifier AttributeList? _ Block
    method ClassBlock($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $class_name;
        my $parent;
        my @body;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if ($focus isa Chalk::IR::Node::Constant) {
                if (!defined $class_name) {
                    # First Constant is the class name (from QualifiedIdentifier)
                    $class_name = $focus;
                }
            } elsif (defined $rule && $rule eq 'Block') {
                # Block returns { stmts, graph, type }; extract stmts.
                my $stmts = _block_stmts($focus);
                @body = $stmts->@* if defined $stmts;
            } elsif (ref($focus) eq 'ARRAY') {
                if (defined $rule && $rule eq 'AttributeList') {
                    # AttributeList returns arrayref of attribute data
                    # Look for :isa(Parent) -> parent name Constant
                    for my $attr ($focus->@*) {
                        if (ref($attr) eq 'HASH') {
                            if (defined $attr->{name} && $attr->{name} eq 'isa'
                                    && defined $attr->{value}) {
                                $parent = $factory->make('Constant',
                                    const_type => 'identifier',
                                    value      => $attr->{value},
                                );
                            }
                        }
                    }
                } else {
                    # Fallback: use as body
                    @body = $focus->@*;
                }
            }
        }

        my $name_str   = defined $class_name ? $class_name->value() : '<unknown>';
        my $parent_str = defined $parent     ? $parent->value()     : undef;
        return Chalk::IR::ClassInfo->new( name => $name_str, parent => $parent_str, is_statement => true )
            unless grep { ( $_->rule() // '' ) eq 'Block' } @leaves;
        return $self->_class_of( $ctx, $name_str, $parent_str, @body );
    }

    # _class_of($ctx, $name, $parent_name, @body) -> the class's ClassInfo, its
    # members declared on the MOP.
    method _class_of ( $ctx, $name_str, $parent_str, @body ) {
        # Partition body items by type for structured access.
        # The body array preserves declaration order for ordered iteration.
        my @fields;
        my @methods;
        my @subs;
        for my $item (@body) {
            if ($item isa Chalk::IR::FieldInfo) {
                push @fields, $item;
            } elsif ($item isa Chalk::IR::MethodInfo) {
                push @methods, $item;
            } elsif ($item isa Chalk::IR::SubInfo) {
                push @subs, $item;
            }
        }

        # Populate MOP with the class and its members when a MOP is present.
        my $mop = $ctx->mop;
        if (defined $mop) {
            my $superclass_obj = defined $parent_str
                ? $mop->for_class($parent_str)
                : undef;
            my $mop_class = $mop->declare_class($name_str,
                (defined $superclass_obj ? (superclass => $superclass_obj) : ()),
                (defined $parent_str ? (parent_name => $parent_str) : ()),
                is_class => true,
            );

            for my $item (@body) {
                if ($item isa Chalk::IR::FieldInfo) {
                    my $sigil = substr($item->name(), 0, 1);
                    # Extract :param name and build attribute string list from FieldInfo.
                    # FieldInfo attributes are hashrefs with {name, value}.
                    my $param_name = undef;
                    my @attr_list;
                    for my $attr ($item->attributes()->@*) {
                        if (ref($attr) eq 'HASH' && defined $attr->{name}) {
                            push @attr_list, ":$attr->{name}";
                            if ($attr->{name} eq 'param') {
                                $param_name = $attr->{value} // substr($item->name(), 1);
                            }
                        }
                    }
                    my $default_value = $item->default_value();
                    $mop_class->declare_field($item->name(),
                        sigil       => $sigil,
                        param_name  => $param_name,
                        attributes  => \@attr_list,
                        (defined $default_value
                            ? (default_value => $default_value,
                               has_default   => true)
                            : ()),
                    );
                } elsif ($item isa Chalk::IR::MethodInfo) {
                    my @bindings = grep {
                        blessed($_) && $_ isa Chalk::IR::Node::VarDecl
                    } $item->body->@*;
                    $mop_class->declare_method($item->name(),
                        params      => $item->params(),
                        return_type => $item->return_type(),
                        body        => $item->body(),
                        # (its body: the parser's graph, else an empty one -- the MOP makes none)
                        graph => $item->graph() // Chalk::IR::Graph->new,
                        lexical_bindings => \@bindings,
                    );
                } elsif ($item isa Chalk::IR::SubInfo) {
                    $mop_class->declare_sub($item->name(),
                        params => $item->params(),
                        _signature_opt($item),
                        body   => $item->body(),
                        # (its body: the parser's graph, else an empty one -- the MOP makes none)
                        graph => $item->graph() // Chalk::IR::Graph->new,
                    );
                } elsif ($item isa Chalk::IR::UseInfo) {
                    if ($item->name eq 'constant') {
                        # `use constant { K => V, ... };` — extract
                        # constant pairs from args[0]'s HashRef and
                        # route each to declare_use_constant. Do NOT
                        # also declare_import; conflating the two
                        # forced Target::C to walk the body twice.
                        my $args = $item->args;
                        if (ref($args) eq 'ARRAY' && @$args) {
                            my $hash = $args->[0];
                            if (defined $hash
                                    && $hash isa Chalk::IR::Node::HashLiteral) {
                                my $pairs = $hash->inputs->[0];
                                if (ref($pairs) eq 'ARRAY') {
                                    for (my $i = 0; $i < @$pairs; $i += 2) {
                                        my $k = $pairs->[$i];
                                        my $v = $pairs->[$i + 1];
                                        next unless $k isa Chalk::IR::Node::Constant;
                                        next unless $v isa Chalk::IR::Node::Constant;
                                        $mop_class->declare_use_constant(
                                            $k->value, $v);
                                    }
                                }
                            }
                        }
                    } else {
                        $mop_class->declare_import($item->name(),
                            args => [$item->args->@*],
                        );
                    }
                } elsif ($item isa Chalk::IR::Node::VarDecl || $item isa Chalk::IR::Node::ListAssign) {
                    Chalk::Bootstrap::Perl::Actions::declare_class_lexical( $mop_class, $item );
                } elsif (ref($item) eq 'HASH' && exists $item->{__adjust_body}) {
                    $mop_class->declare_adjust( graph => Chalk::IR::Graph->new );   # (the MOP makes no body)
                }
                # __phaser_block markers in class body intentionally ignored —
                # full phaser MOP integration deferred. The PhaserBlock is
                # captured as a marker so parse succeeds; codegen drops it.
            }

            # Phase 4 post-pass: now that every method in this class is
            # registered on the MOP, walk each method's graph for Call
            # nodes whose target is still undef and resolve them via
            # $mop->find_method. Catches same-class self-calls that
            # MethodCall couldn't resolve earlier (bottom-up order has
            # the inner action firing before the outer ClassBlock).
            for my $method ($mop_class->methods) {
                my $graph = $method->graph;
                next unless defined $graph;
                for my $n ($graph->nodes->@*) {
                    next unless blessed($n) && $n isa Chalk::IR::Node::Call;
                    next if defined $n->target;
                    next unless $n->dispatch_kind eq 'method';
                    my $resolved = $mop->find_method($n->name);
                    $n->set_target($resolved) if defined $resolved;
                }
            }
        }

        return Chalk::IR::ClassInfo->new(
            name    => $name_str,
            parent  => $parent_str,
            fields  => \@fields,
            methods => \@methods,
            subs    => \@subs,
            body    => \@body,
        );
    }

    # §9 MethodDefinition ::= /method\b/ WS QualifiedIdentifier AttributeList? _ Signature? _ Block
    method MethodDefinition($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $method_name;
        my @params;
        my @body;
        my $body_graph;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if ($focus isa Chalk::IR::Node::Constant
                    && !defined $method_name) {
                $method_name = $focus;
            } elsif (defined $rule && $rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                @body = $stmts->@* if defined $stmts;
                if (ref($focus) eq 'HASH' && defined $focus->{graph}) {
                    $body_graph = $focus->{graph};
                }
            } elsif (ref($focus) eq 'ARRAY') {
                if (defined $rule && ($rule eq 'Signature'
                        || $rule eq 'SignatureParams')) {
                    @params = $focus->@*;
                } else {
                    # Ambiguous: if we haven't seen params yet and items look
                    # like param names, treat as params. Otherwise body.
                    if (!@body) {
                        @body = $focus->@*;
                    }
                }
            }
        }

        # TypeInference is the sole authority for method return types.
        # TI's body analysis produces rich types (Int, Str, Boolean, etc.)
        # via TypeInferenceActions::MethodDefinition which sets
        # method_return_type in the TI focus hash.
        my $method_name_str = defined $method_name ? $method_name->value() : '<unknown>';
        my $ti_ctx = Chalk::Bootstrap::Semiring::SemanticAction->current_type_context();
        die "MethodDefinition: TI context unavailable for '$method_name_str'"
            unless defined $ti_ctx;
        my $ti_focus = $ti_ctx->extract();
        die "MethodDefinition: TI focus missing for '$method_name_str'"
            unless defined $ti_focus && ref($ti_focus) eq 'HASH';

        my $return_type;
        if (defined $ti_focus->{method_return_type}) {
            $return_type = $ti_focus->{method_return_type};
        } else {
            $return_type = 'Void';
        }

        my $fixed_body = \@body;

        my $method_name_val = defined $method_name ? $method_name->value() : '<unknown>';
        my @param_strs = map { $_->value() } @params;

        # Block synthesized the data-flow graph; finalize it with
        # schedule annotations, fall-through Return synthesis, and
        # control-flow inner-body seeding for codegen.
        my $graph = $self->_finalize_body_graph($ctx, $fixed_body, $body_graph);

        return Chalk::IR::MethodInfo->new(
            name        => $method_name_val,
            params      => \@param_strs,
            return_type => $return_type,
            body        => $fixed_body,
            graph       => $graph,
        );
    }


    # §9 SubroutineDefinition — compile sub declarations into SubInfo structs.
    # Grammar: /sub\b/ WS QualifiedIdentifier _ Signature? _ Block
    #        | /(?:my|our|state)\b/ WS /sub\b/ WS QualifiedIdentifier _ Signature? _ Block
    # Produces SubInfo with name, params (plain strings), body, and scope.
    # Also records the scope (bare = package, my/our/state = lexical).
    method SubroutineDefinition($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $sub_name;
        my @params;
        my $has_signature = false;
        my @body;
        my $scope = 'package';  # default for bare `sub`
        my $body_graph;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            # Plain string from regex scan (e.g., /(?:my|our|state)\b/ or /sub\b/)
            if (!ref($focus) && defined $focus && !defined $sub_name) {
                if ($focus =~ /^(?:my|our|state)$/) {
                    $scope = $focus;
                    next;
                }
                next if $focus eq 'sub';
            }

            if ($focus isa Chalk::IR::Node::Constant
                    && !defined $sub_name) {
                my $val = $focus->value();
                # Check for lexical scope prefix (my/our/state)
                if ($val =~ /^(?:my|our|state)$/) {
                    $scope = $val;
                    next;
                }
                # Skip the 'sub' keyword itself
                next if $val eq 'sub';
                $sub_name = $focus;
            } elsif (defined $rule && $rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                @body = $stmts->@* if defined $stmts;
                if (ref($focus) eq 'HASH' && defined $focus->{graph}) {
                    $body_graph = $focus->{graph};
                }
            } elsif (ref($focus) eq 'ARRAY') {
                if (defined $rule && ($rule eq 'Signature'
                        || $rule eq 'SignatureParams')) {
                    @params = $focus->@*;
                    $has_signature = true;
                } else {
                    if (!@body) {
                        @body = $focus->@*;
                    }
                }
            }
        }

        # If we couldn't find the sub name, skip this node
        return unless defined $sub_name;

        my $fixed_body = \@body;

        my $sub_name_val = $sub_name->value();
        my @param_strs = map { $_->value() } @params;

        my $graph = $self->_finalize_body_graph($ctx, $fixed_body, $body_graph);

        return Chalk::IR::SubInfo->new(
            name          => $sub_name_val,
            params        => \@param_strs,
            body          => $fixed_body,
            scope         => $scope,
            graph         => $graph,
            has_signature => $has_signature,
        );
    }

    # Finalize a method/sub body graph: walk the Context subtree to collect
    # control-flow annotations (if_node, loop, try_node) into the graph's
    # schedule, synthesize an implicit Return on fall-through bodies, and
    # seed any control-flow inner-body statements into the cache for codegen.
    #
    # Block already synthesizes the data-flow graph via merge() calls from
    # inner VariableDeclaration / AssignmentExpression actions, so this
    # helper does NOT (and must not) re-seed Start - the graph's own
    # start() accessor finds it via cache scan.
    method _finalize_body_graph($ctx, $fixed_body, $body_graph) {
        my $graph = $body_graph // Chalk::IR::Graph->new;

        # Collect structural annotation entries into the graph's schedule.
        # Codegen (Perl/Target/Perl.pm:_emit_method_decl) consumes this to
        # populate %_cfg_lookup for if/loop/try emission.
        my $schedule = $graph->schedule();
        my @stack = ($ctx);
        while (@stack) {
            my $c = pop @stack;
            my $ann = $c->annotations();
            if (defined $ann
                    && (defined $ann->{if_node}
                        || defined $ann->{loop}
                        || defined $ann->{try_node})) {
                my $ir_node = $c->extract();
                if (defined $ir_node && ref($ir_node)) {
                    $schedule->{refaddr($ir_node)} = $ann;
                }
                if (defined $ann->{try_node} && ref($ann->{try_node})) {
                    $schedule->{refaddr($ann->{try_node})} = $ann;
                }
            }
            push @stack, reverse $c->children()->@*;
        }

        # Collect explicit Return/Unwind nodes from the body.
        my @returns;
        for my $stmt ($fixed_body->@*) {
            if ($stmt isa Chalk::IR::Node::Return
                    || $stmt isa Chalk::IR::Node::Unwind) {
                push @returns, $stmt;
            }
        }

        # Perl's implicit-return semantics: when no explicit Return/Unwind
        # was found and the body is non-empty, the last expression is the
        # implicit return value. Wrap it in a Return CFG node so the graph
        # is always properly terminated. Its control predecessor is the
        # chain tail before that value: the value's own control_in when the
        # value is an effect on the chain (`print ...; exit 3`), else the
        # last statement on the chain -- a VarDecl or any effect. Looking
        # only for a VarDecl left `print STDERR ...; exit 255` without its
        # print: the scheduler walks the chain and never reached it.
        if (!@returns && $fixed_body->@*) {
            my $last = $fixed_body->[-1];
            if (ref($last) && blessed($last) && $last->isa('Chalk::IR::Node')) {
                my $return_ctrl = $graph->start() // $factory->make('Start');
                my sub on_chain($n) {
                    return $n->can('control_in') && defined $n->control_in;
                }
                if (on_chain($last)) {
                    $return_ctrl = $last->control_in;
                } else {
                    for my $stmt (reverse $fixed_body->@[0 .. $fixed_body->$#* - 1]) {
                        next unless ref($stmt) && blessed($stmt)
                            && $stmt->isa('Chalk::IR::Node');
                        if ($stmt isa Chalk::IR::Node::VarDecl
                                || $stmt isa Chalk::IR::Node::ListAssign
                                || on_chain($stmt)) {
                            $return_ctrl = $stmt;
                            last;
                        }
                    }
                }
                my $implicit_return = $factory->make_cfg('Return',
                    inputs    => [$last],
                    synthetic => true,
                );
                $implicit_return->set_control_in($return_ctrl);
                push @returns, $implicit_return;
            }
        }

        # Seed Returns + control-flow inner-body statements so codegen can
        # reach them. The Block fixup already merged the data-flow chain;
        # this adds nodes that the schedule annotations reference but the
        # main chain doesn't (then_stmts/else_stmts/loop bodies).
        #
        # Phase 7b Stage 1: transitively seed everything reachable from
        # these roots via inputs(). The graph's %cache becomes the
        # complete set of IR nodes for this body; foreign or orphan
        # nodes built through the singleton factory but never reached
        # from this body's roots stay out. This is what enables safe
        # bidirectional traversal in Graph::nodes() — consumer pointers
        # may cross graph boundaries, but cache-membership filtering
        # keeps the result graph-local.
        my @seeds = @returns;
        for my $state (values $schedule->%*) {
            for my $key (qw(then_stmts else_stmts statements body_stmts)) {
                next unless defined $state->{$key}
                    && ref($state->{$key}) eq 'ARRAY';
                push @seeds, $state->{$key}->@*;
            }
            # CFG nodes the annotation points to (the If/Loop/Try itself
            # and its surrounding Region/Proj structure) are seed roots
            # even if no body data-flow reaches them.
            for my $key (qw(if_node loop try_node region
                             body_proj exit_proj true_proj false_proj
                             loop_if exit_ctrl)) {
                push @seeds, $state->{$key} if defined $state->{$key};
            }
        }

        my %seen;
        my @worklist = grep { defined $_ && ref($_) && blessed($_)
                              && $_->isa('Chalk::IR::Node') } @seeds;
        while (my $n = shift @worklist) {
            next if $seen{$n->id}++;
            $graph->_seed($n);
            for my $input ($n->inputs->@*) {
                if (ref($input) eq 'ARRAY') {
                    for my $el ($input->@*) {
                        next unless defined $el && blessed($el)
                            && $el->isa('Chalk::IR::Node');
                        push @worklist, $el;
                    }
                    next;
                }
                next unless defined $input && blessed($input)
                    && $input->isa('Chalk::IR::Node');
                push @worklist, $input;
            }
            # Control is a hash-excluded use-def edge (control_in), not an
            # inputs() slot for Return/Unwind/Call/etc. Follow it so the
            # effect chain (each statement's control predecessor) is part
            # of the seeded graph, preserving full reachability.
            my $ctrl = $n->control_in;
            if (defined $ctrl && blessed($ctrl)
                    && $ctrl->isa('Chalk::IR::Node')) {
                push @worklist, $ctrl;
            }
        }

        return $graph;
    }

    # §9 AdjustBlock ::= /ADJUST\b/ _ Block
    # Returns a hashref marker so ClassBlock can identify and register ADJUST blocks.
    method AdjustBlock($ctx) {
        my @body;
        for my $leaf (_collect_ir_leaves($ctx)) {
            my $focus = $leaf->extract();
            my $stmts = _block_stmts($focus);
            if (defined $stmts) {
                @body = $stmts->@*;
            }
        }

        return { __adjust_body => \@body };
    }

    # §9 PhaserBlock ::= /(?:BEGIN|END|INIT|CHECK|UNITCHECK)\b/ _ Block
    # Phaser blocks are runtime-side-effect constructs (Perl phase hooks).
    # Captured as a marker for now; full phaser-IR integration deferred.
    # Returning the marker rather than undef so StatementItem can include
    # it (matches AdjustBlock pattern).
    method PhaserBlock($ctx) {
        my $name;
        my @body;
        my $text = $ctx->scanned_text() // '';
        if ($text =~ /^(BEGIN|END|INIT|CHECK|UNITCHECK)\b/) {
            $name = $1;
        }
        for my $leaf (_collect_ir_leaves($ctx)) {
            my $focus = $leaf->extract();
            my $stmts = _block_stmts($focus);
            if (defined $stmts) {
                @body = $stmts->@*;
            }
        }
        return { __phaser_block => { name => $name, body => \@body } };
    }

    # §9 TryCatchStatement — try/catch error handling
    # Grammar: /try\b/ _ Block _ /catch\b/ _ /\(/ _ ScalarVariable _ /\)/ _ Block
    # Children: Block (try body), ScalarVariable (catch var), Block (catch body)
    method TryCatchStatement($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $try_body;
        my $catch_var;
        my $catch_body;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            # Block leaves are the try and catch bodies (in source order).
            if (defined $rule && $rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                if (defined $stmts) {
                    if (!defined $try_body) {
                        $try_body = $stmts;
                    } else {
                        $catch_body = $stmts;
                    }
                }
            } elsif (ref($focus) eq 'ARRAY' && !defined $try_body) {
                $try_body = $focus;
            } elsif ($focus isa Chalk::IR::Node::Constant && !defined $catch_var) {
                # Constant node is the catch variable name
                $catch_var = $focus->value();
            } elsif (ref($focus) eq 'ARRAY' && defined $try_body) {
                $catch_body = $focus;
            }
        }

        return undef unless defined $try_body;

        $catch_body //= [];
        $catch_var //= '$_';

        # Build annotation entry with try_node key (same pattern as IfStatement)
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            my $scope = _ctx_scope($ctx);
            if (defined $scope) {
                my $catch_var_const = $factory->make('Constant',
                    const_type => 'variable',
                    value      => $catch_var,
                );
                my $try_node = $ctx->factory->make('TryCatch',
                    inputs       => [$try_body, $catch_var_const, $catch_body],
                );
                _thread_control_head($ctx, $try_node, $factory);

                # Phase 1 migration 4: mirror try/catch metadata onto the
                # TryCatch node's schedule_data so the scheduler can read
                # it without consulting Context annotations. The Context
                # annotation below is kept alive until Phase 5 cutover.
                $try_node->set_schedule_data(
                    Chalk::Scheduler::EagerPinning::TryCatch->new(
                        node        => $try_node,
                        catch_var   => $catch_var,
                        try_stmts   => $try_body,
                        catch_stmts => $catch_body,
                    )
                );

                $sa->update_annotations({
                    try_node    => $try_node,
                    try_stmts   => $try_body,
                    catch_var   => $catch_var,
                    catch_stmts => $catch_body,
                });
                return $try_node;
            }
        }

        return undef;
    }

    # §10 AttributeList ::= WS Attribute | AttributeList WS Attribute
    # Returns arrayref of attribute hashrefs {name => $str, value => $str_or_undef}
    method AttributeList($ctx) {
        my @attrs;
        for my $val (_collect_ir_values($ctx)) {
            if (ref($val) eq 'ARRAY') {
                push @attrs, $val->@*;
            } elsif (ref($val) eq 'HASH') {
                push @attrs, $val;
            }
        }
        return \@attrs;
    }

    # §10 Attribute ::= /:/ _ QualifiedIdentifier | /:/ _ QualifiedIdentifier _ /\(/ _ QualifiedIdentifier _ /\)/
    # Returns plain hashref {name => $str, value => $str_or_undef}
    method Attribute($ctx) {
        my @constants = _collect_constants($ctx);
        my $attr_name  = $constants[0];  # QualifiedIdentifier (attribute name)
        my $attr_value = $constants[1];  # QualifiedIdentifier (optional, e.g. parent in :isa(Parent))

        return {
            name  => defined $attr_name  ? $attr_name->value()  : undef,
            value => defined $attr_value ? $attr_value->value() : undef,
        };
    }

    # §11 Signature ::= /\(/ _ /\)/ | /\(/ _ SignatureParams _ /\)/
    # Returns arrayref of param name Constants
    method Signature($ctx) {
        my @values = _collect_ir_values($ctx);
        for my $val (@values) {
            return $val if ref($val) eq 'ARRAY';
        }
        return [];
    }

    # §11 SignatureParams ::= SignatureParam | SignatureParams _ /,/ _ SignatureParam
    method SignatureParams($ctx) {
        my @params;
        for my $val (_collect_ir_values($ctx)) {
            if (ref($val) eq 'ARRAY') {
                push @params, $val->@*;
            } elsif ($val isa Chalk::IR::Node::Constant) {
                push @params, $val;
            }
        }
        return \@params;
    }

    # §11 SignatureParam — transparent
    method SignatureParam($ctx) {
        my @values = _collect_ir_values($ctx);
        for my $val (@values) {
            return $val if $val isa Chalk::IR::Node::Constant;
        }
        return undef;
    }

    # §11 ScalarSignatureParam ::= ScalarVariable | ScalarVariable _ /=/ _ Expression
    method ScalarSignatureParam($ctx) {
        # Get the variable name from scanned text
        my $text = $ctx->scanned_text();
        # Just the variable name (first $word); a nameless one is its sigil,
        # and keeps its place: `($, $b)` has $b second.
        if ($text =~ /(\$\w*)/) {
            return _make_var_const($factory, $1);
        }
        return undef;
    }

    # §11 SlurpySignatureParam — return variable name
    method SlurpySignatureParam($ctx) {
        my $text = $ctx->scanned_text();
        if ($text =~ /([@%]\w*)/) {
            return _make_var_const($factory, $1);
        }
        return undef;
    }

    # §12 Expression — transparent pass-through
    method Expression($ctx) {
        my @values = _collect_ir_values($ctx);
        for my $val (@values) {
            return $val if $val isa Chalk::IR::Node;
        }
        return undef;
    }

    # §12 ExpressionList — collect items into a first-class ExpressionList IR node.
    # Previously returned a plain arrayref; now returns an IR node so
    # statement-context callers receive ONE value instead of N siblings.
    # Consumers that need the raw list call ->items() on the node.
    method ExpressionList($ctx) {
        my @items;
        for my $val (_collect_ir_values($ctx)) {
            if ($val isa Chalk::IR::Node::ExpressionList) {
                push @items, $val->items()->@*;
            } elsif (ref($val) eq 'ARRAY') {
                push @items, $val->@*;
            } elsif ($val isa Chalk::IR::Node) {
                push @items, $val;
            }
        }
        return $ctx->factory->make('ExpressionList',
            inputs       => [\@items],
        );
    }

    # Is a bare word, alone as a term, a call of perl's builtin of that name?
    # perl says so: a builtin that may be called with no operand (`time`,
    # `wantarray`, `shift`, `caller`, `lc` of $_, `__PACKAGE__`) has a
    # CORE:: prototype that is empty, optional (`;...`) or `_`. die and warn
    # take a LIST (`@`), and called bare they raise or warn with nothing. A
    # word the grammar has a rule of its own for (KeywordTable) never gets
    # here as a bare term.
    my sub _is_bare_builtin($word) {
        return true if $word eq 'die' || $word eq 'warn';
        return false if Chalk::Grammar::Perl::KeywordTable::is_keyword($word);
        my $proto = eval { prototype("CORE::$word") };
        return defined $proto && $proto =~ /\A(?:;|_|\z)/ ? true : false;
    }

    # §13 Atom — transparent pass-through
    method Atom($ctx) {
        my @values = _collect_ir_values($ctx);
        # (a word before `=>` is FatCommaWord's string, no call)
        my $is_word = grep { ($_->rule() // '') eq 'QualifiedIdentifier' } _collect_ir_leaves($ctx);
        for my $val (@values) {
            if ($is_word && $val isa Chalk::IR::Node::Constant
                    && ($ctx->scanned_text() // '') =~ /\A\s*([a-zA-Z_]\w*)\s*\z/
                    && _is_bare_builtin($1)) {
                return $self->_bare_word_call($ctx, $1);
            }
            return $val if $val isa Chalk::IR::Node;
        }
        return undef;
    }

    # A word perl quotes: before `=>` (FatCommaWord) or alone in a hash
    # subscript's braces (BareKey). Its string, whatever word it is.
    method FatCommaWord($ctx) {
        return _make_const($factory, ($ctx->scanned_text() // '') =~ s/^\s+|\s+$//gr);
    }
    method BareKey($ctx) {
        return _make_const($factory, ($ctx->scanned_text() // '') =~ s/^\s+|\s+$//gr);
    }

    # A bare builtin as a term (`open(...) or die`, `return time`): perl
    # calls it with no operand -- it is no string. Where perl quotes the word
    # instead (`{time}`, `time => 1`), the grammar reads it as BareKey or
    # FatCommaWord, never as this term.
    method _bare_word_call($ctx, $word) {
        my $node;
        if ($word eq 'die') {
            $node = $factory->make_cfg('Unwind', inputs => [[]]);
            $node->set_control_in($ctx->control_head // $factory->make('Start'));
        } else {
            $node = $ctx->factory->make('Call',
                dispatch_kind => 'builtin',
                name          => $word,
                paren_form    => false,
                inputs        => [_make_const($factory, $word), []],
            );
        }
        return $node;
    }

    # §16 CallExpression — detect return/die builtins, produce IR nodes
    # CallExpression ::= QualifiedIdentifier _ /\(/ _ ExpressionList? _ /\)/
    #                   | QualifiedIdentifier WS ExpressionList
    #                   | QualifiedIdentifier WS Block WS ExpressionList
    #                   | QualifiedIdentifier WS Block
    method CallExpression($ctx) {
        # Extract function name from scanned text
        my $func_name;
        my @leaves = _collect_ir_leaves($ctx);

        # print/printf/say with a filehandle as the indirect object: alts
        # 4-5 (`print $fh LIST`, `print($fh LIST)`) carry an IndirectHandle;
        # alts 2-3 spell it as a block (`print {EXPR} LIST`). The handle is
        # the first argument, and the Call says so (indirect_handle).
        my ($print_name) = ($ctx->scanned_text() // '') =~ /\A\s*(print|printf|say)\b/;
        if (defined $print_name) {
            my ($handle_leaf) = grep { ($_->rule() // '') eq 'IndirectHandle'
                                       || ($_->rule() // '') eq 'Block' } @leaves;
            # (`print {$fh}` with no list, alt 3, is perl's syntax error; it
            # also completes on the way to `print {$fh} LIST`, so it is
            # left to the generic path rather than refused here.)
            my $has_list = grep { ($_->rule() // '') eq 'ExpressionList'
                                  || $_->extract() isa Chalk::IR::Node::ExpressionList } @leaves;
            if (defined $handle_leaf && ($handle_leaf->rule() eq 'IndirectHandle' || $has_list)) {
                my $handle = $handle_leaf->extract();
                if ($handle_leaf->rule() eq 'Block') {
                    my $stmts = _block_stmts($handle);
                    my @stmts = defined $stmts ? $stmts->@* : ();
                    die "GAP: $print_name {BLOCK} whose block is not one expression has no IR (the handle is an expression)\n"
                        unless @stmts == 1 && $stmts[0] isa Chalk::IR::Node;
                    $handle = $stmts[0];
                }
                my @list;
                for my $leaf (@leaves) {
                    next if refaddr($leaf) == refaddr($handle_leaf);
                    my $focus = $leaf->extract();
                    next if $focus isa Chalk::IR::Node::Constant
                        && ($leaf->rule() // '') eq 'QualifiedIdentifier'
                        && ($focus->value() // '') eq $print_name;
                    if ($focus isa Chalk::IR::Node::ExpressionList) {
                        push @list, $focus->items()->@*;
                    } elsif (ref($focus) eq 'ARRAY') {
                        push @list, $focus->@*;
                    } elsif ($focus isa Chalk::IR::Node) {
                        push @list, $focus;
                    }
                }
                my $name_node = _make_const($factory, $print_name);
                return $ctx->factory->make('Call',
                    dispatch_kind   => 'builtin',
                    name            => $print_name,
                    paren_form      => (($ctx->scanned_text() // '') =~ /\A\s*\w+\s*\(/ ? true : false),
                    indirect_handle => true,
                    inputs          => [$name_node, [$handle, @list]],
                );
            }
        }

        # Find the identifier (first Constant leaf that looks like a name)
        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();
            if ($focus isa Chalk::IR::Node::Constant
                    && defined $rule
                    && $rule eq 'QualifiedIdentifier') {
                $func_name = $focus->value();
                last;
            }
        }

        # If no named leaf, try scanning text for identifier
        if (!defined $func_name) {
            my $text = $ctx->scanned_text();
            if ($text =~ /^[\s]*([a-zA-Z_]\w*)/) {
                $func_name = $1;
            }
        }

        # Collect argument values, preserving Block as AnonSubExpr
        my @args;
        my $has_block = false;
        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();
            # Skip the function name itself
            next if $focus isa Chalk::IR::Node::Constant
                && defined $rule
                && $rule eq 'QualifiedIdentifier'
                && defined $focus->value()
                && $focus->value() eq $func_name;

            # Block argument (map { BLOCK } LIST form): wrap as AnonSubExpr
            if (defined $rule && $rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                my @body = defined $stmts
                    ? $stmts->@*
                    : (defined $focus && !ref($focus) ? ($focus) : ());
                my $block_node = $ctx->factory->make('AnonSub',
                    inputs       => [[], \@body],
                );
                unshift @args, $block_node;
                $has_block = true;
                next;
            }

            if ($focus isa Chalk::IR::Node::ExpressionList) {
                push @args, $focus->items()->@*;
            } elsif (ref($focus) eq 'ARRAY') {
                push @args, $focus->@*;
            } elsif ($focus isa Chalk::IR::Node) {
                push @args, $focus;
            }
        }

        if (defined $func_name && $func_name eq 'return') {
            # return EXPR → Return CFG node
            my $value   = $args[0]; # single value for Tier A
            my $control = $ctx->control_head // $factory->make('Start');
            my $ret = $factory->make_cfg('Return',
                inputs => [$value],
            );
            $ret->set_control_in($control);
            return $ret;
        }

        if (defined $func_name && $func_name eq 'die') {
            # die EXPR → Unwind CFG node (exceptional exit)
            my $control = $ctx->control_head // $factory->make('Start');
            my $unwind = $factory->make_cfg('Unwind',
                inputs => [\@args],
            );
            $unwind->set_control_in($control);
            return $unwind;
        }

        # next/last/redo LABEL: the bareword is the loop's label, not a
        # string or a call (perl reads the word after a loop jump as one).
        if (defined $func_name && $func_name =~ /\A(?:next|last|redo)\z/ && @args == 1
                && $args[0] isa Chalk::IR::Node::Constant
                && ($ctx->scanned_text() // '') =~ /\A\s*\Q$func_name\E\s+([a-zA-Z_]\w*)\s*\z/
                && ($args[0]->value() // '') eq $1) {
            my $name_node = _make_const($factory, $func_name);
            return $ctx->factory->make('Call',
                dispatch_kind => 'builtin',
                name          => $func_name,
                inputs        => [$name_node,
                    [$factory->make('Constant', const_type => 'label', value => $1)]],
            );
        }

        # Generic builtin or function call → BuiltinCall
        if (defined $func_name) {
            my $name_node = _make_const($factory, $func_name);
            # Detect paren-form vs bare-form call from scanned text.
            # Alt 0 is `QualifiedIdentifier _ /\(/ _ ExpressionList? _ /\)/`:
            # the identifier is immediately followed by `(` (with optional
            # whitespace). Alts 1-3 are bare forms (no immediate paren).
            # paren_form is recorded on the Call node so consumers can
            # distinguish bounded calls (should not unwrap) from bare-form
            # calls that may participate in postfix-chain stitching.
            my $text = $ctx->scanned_text() // '';
            my $is_paren_form = $text =~ /^\s*[\w:]+\s*\(/ ? true : false;
            # `print STDERR LIST`: perl reads a bareword after print, say or
            # printf, followed by its list with no comma, as the filehandle.
            # The grammar sees a bare call `STDERR LIST` as the first
            # argument; it is the handle, a `filehandle` Constant, and its
            # list is print's. (An upper-case bareword: perl's own handles
            # and the ones a program opens by convention.)
            if ($func_name =~ /\A(?:print|say|printf)\z/ && @args
                    && $args[0] isa Chalk::IR::Node::Call
                    && $args[0]->dispatch_kind() eq 'builtin'
                    && !$args[0]->paren_form()
                    && $args[0]->name() =~ /\A[A-Z][A-Z0-9_]*\z/) {
                my $handle = shift @args;
                unshift @args,
                    $factory->make('Constant', const_type => 'filehandle', value => $handle->name()),
                    $handle->inputs()->[1]->@*;
            }
            my $call = $ctx->factory->make('Call',
                dispatch_kind => 'builtin',
                name          => $name_node->value(),
                paren_form    => $is_paren_form,
                inputs        => [$name_node, \@args],
            );
            return $call;
        }

        return undef;
    }

    # §19 Literal — transparent pass-through
    method Literal($ctx) {
        my @values = _collect_ir_values($ctx);
        for my $val (@values) {
            return $val if $val isa Chalk::IR::Node;
        }
        # Handle undef/true/false literals by scanned text
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        # The keywords, typed as the rest of the IR types them (Analysis's
        # `undef` Constant, the loop's `bool` true): as `string` Constants
        # they were the same node as the strings 'undef', 'true', 'false'.
        return _make_keyword_const($factory, $text)
            if $text eq 'undef' || $text eq 'true' || $text eq 'false';
        return undef;
    }

    # §19 StringLiteral — extract string content
    # For double-quoted strings with $variable interpolation, returns
    # Constructor:InterpolatedString. Otherwise returns a plain Constant.
    method StringLiteral($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        # Strip quotes from single-quoted strings (no interpolation)
        if ($text =~ /^'((?:[^'\\]|\\.)*)'$/) {
            my $content = $1;
            $content =~ s/\\'/'/g;
            $content =~ s/\\\\/\\/g;
            return _make_const($factory, $content);
        }
        # Double-quoted strings: check for $variable interpolation
        if ($text =~ /^"((?:[^"\\]|\\.)*)"$/) {
            return $self->_double_quoted($ctx, $1);
        }
        # q{...} q[...] q(...): single-quoted, the delimiters not part of
        # the string. A backslash escapes a backslash or a delimiter only.
        # (q{} nests its braces: the body is B; q() its parens: P.)
        if ($text =~ /\Aq\s*(?:\{(?<B>(?:[^{}\\]|\\.|\{(?&B)\})*)\}|\[((?:[^\]\\]|\\.)*)\]|\((?<P>(?:[^()\\]|\\.|\((?&P)\))*)\))\z/s) {
            my ($content, $delims) = defined $+{B} ? ($+{B}, '{}')
                : defined $+{P} ? ($+{P}, '()') : ($2, '[]');
            $content =~ s/\\([\\\Q$delims\E])/$1/g;
            return _make_const($factory, $content);
        }
        # qq{...} qq[...] qq(...): double-quoted, interpolated, delimiters
        # dropped.
        if ($text =~ /\Aqq\s*(?:\{(?<B>(?:[^{}\\]|\\.|\{(?&B)\})*)\}|\[((?:[^\]\\]|\\.)*)\]|\((?<P>(?:[^()\\]|\\.|\((?&P)\))*)\))\z/s) {
            return $self->_double_quoted($ctx, $+{B} // $+{P} // $2);
        }
        # Backticks and qx(...) qx{...} qx[...]: run the command, its output
        # the value. perl interpolates the command as a double-quoted string.
        if ($text =~ /\A`((?:[^`\\]|\\.)*)`\z/s
                || $text =~ /\Aqx\s*(?:\(((?:[^)\\]|\\.)*)\)|\{(?<B>(?:[^{}\\]|\\.|\{(?&B)\})*)\}|\[((?:[^\]\\]|\\.)*)\])\z/s) {
            # (qx{} nests its braces: the body is B)
            my $command = $1 // $+{B} // $3;
            return $ctx->factory->make('BacktickExpr',
                inputs => [$self->_double_quoted($ctx, $command)],
            );
        }
        die "GAP: a string literal spelled $text has no IR\n";
    }

    # The value of a double-quoted string's CONTENT (quotes stripped): an
    # Interpolate over its parts, or a plain Constant when it interpolates
    # nothing. A part is a literal run (a string Constant), a variable (a
    # `variable` Constant: `$name`, `$Pkg::name`, `${name}`, `$1`, `$!`,
    # `$@`, `$&`, `$.`, `$0`, `$<`, `$>`, `$]`, `$$`, `$^X`, `@name`), or an
    # element of one (a
    # Subscript: `$a[0]`, `$h{k}`, `$r->{k}[1]`). What perl would
    # interpolate that is none of these is refused by name, never kept as
    # text.
    method _double_quoted($ctx, $content) {
        pos($content) = 0;
        my $parts = $self->_dq_parts($ctx, \$content, false);
        return $self->_dq_value($ctx, $parts);
    }

    # A list of parts as one value: the string when it is all literal, else
    # an Interpolate over them.
    method _dq_value($ctx, $parts) {
        return _make_const($factory, '') unless $parts->@*;
        return $parts->[0]
            if $parts->@* == 1 && $parts->[0] isa Chalk::IR::Node::Constant
            && $parts->[0]->const_type() eq 'string';
        return $ctx->factory->make('Interpolate', inputs => [$parts]);
    }

    # The parts of double-quoted content from pos($$cref): to its end, or --
    # inside a \L \U \Q group ($in_group) -- to the \E that closes it.
    # Case modifiers: \L \U \Q apply lc, uc, quotemeta to their group (a
    # Call part; folded when the group is all literal); \l \u apply
    # lcfirst, ucfirst to the next character or variable. A modifier inside
    # a group, or before anything else, is refused.
    my %DQ_GROUP = (L => 'lc', U => 'uc', Q => 'quotemeta');
    my %DQ_FIRST = (l => 'lcfirst', u => 'ucfirst');
    method _dq_parts($ctx, $cref, $in_group) {
        my @parts;
        my $lit = '';
        my $flush = sub () {
            push @parts, _make_const($factory, $lit) if length $lit;
            $lit = '';
        };
        my $gap = sub ($what) {
            die "GAP: a double-quoted string interpolating $what has no IR\n";
        };
        my $call = sub ($name, $arg) {
            return $ctx->factory->make('Call',
                dispatch_kind => 'builtin',
                name          => $name,
                paren_form    => true,
                inputs        => [_make_const($factory, $name), [$arg]],
            );
        };
        while (pos($$cref) < length $$cref) {
            if ($$cref =~ /\G\\E/gc) {
                last if $in_group;    # (a stray \E is nothing)
            }
            elsif ($$cref =~ /\G\\([LUQ])/gc) {
                my $fn = $DQ_GROUP{$1};
                $gap->("\\$1 inside a \\L, \\U or \\Q group") if $in_group;
                my $inner = $self->_dq_value($ctx, $self->_dq_parts($ctx, $cref, true));
                if ($inner isa Chalk::IR::Node::Constant) {
                    my $v = $inner->value();
                    $lit .= $fn eq 'lc' ? lc $v : $fn eq 'uc' ? uc $v : quotemeta $v;
                } else {
                    $flush->();
                    push @parts, $call->($fn, $inner);
                }
            }
            elsif ($$cref =~ /\G\\([lu])/gc) {
                my $fn = $DQ_FIRST{$1};
                if ($$cref =~ /\G([^\\\$\@])/gc) {
                    $lit .= $fn eq 'lcfirst' ? lcfirst $1 : ucfirst $1;
                } elsif ($$cref =~ /\G(?=[\$\@][\w{])/gc) {
                    # The next variable alone: parse one part from here.
                    my $start = pos($$cref);
                    my $one = $self->_dq_one_part($ctx, $cref, $gap);
                    $flush->();
                    push @parts, $call->($fn, $one);
                } else {
                    $gap->("\\$1 before an escape or a modifier");
                }
            }
            elsif ($$cref =~ /\G\\/gc) {
                $lit .= $self->_dq_escape($cref);
            }
            elsif ($$cref =~ /\G(?=[\$\@])/gc) {
                if ($$cref =~ /\G\@(?![a-zA-Z_{\$:+\-\d])/gc) {
                    $lit .= '@';
                    next;
                }
                $flush->();
                push @parts, $self->_dq_one_part($ctx, $cref, $gap);
            }
            elsif ($$cref =~ /\G([^\\\$\@]+)/gc) {
                $lit .= $1;
            }
        }
        $flush->();
        return \@parts;
    }

    # One interpolated variable or element at pos($$cref) (a `$` or `@`).
    method _dq_one_part($ctx, $cref, $gap) {
        if ($$cref =~ /\G\$\{([a-zA-Z_]\w*|\d+|[!\@&.])\}/gc) {
            return _make_var_const($factory, '$' . $1);
        }
        # `${ name }`, `@{name}`: the variable the braces name.
        if ($$cref =~ /\G([\$\@])\{\s*([a-zA-Z_]\w*)\s*\}/gc) {
            return _make_var_const($factory, $1 . $2);
        }
        # `${ CODE }`, `@{ CODE }` -- "${\ $o->m()}", "@{[ $n + 1 ]}": perl
        # reads the block as code and interpolates the scalar or the array
        # its value refers to. The block's expression is parsed, and the
        # part is its PostfixDeref, as `(CODE)->$*` or `(CODE)->@*` would be.
        if ($$cref =~ /\G([\$\@])\{(?!\^)/gc) {
            my $sigil = $1;
            my $code = $self->_dq_index_code($cref, '{', "$sigil\{ BLOCK }", $gap);
            $$cref =~ /\G\}/gc;
            $gap->("$sigil\{ BLOCK } followed by a subscript") if $$cref =~ /\G(?:[\[{]|->[\[{])/;
            return $ctx->factory->make('PostfixDeref',
                sigil  => $sigil,
                inputs => [$code, _make_const($factory, $sigil)],
            );
        }
        if ($$cref =~ /\G\$((?:::)?[a-zA-Z_]\w*(?:::[a-zA-Z_]\w*)*)/gc) {
            my $name = $1;
            $gap->("\$${name}:: (a package-stash variable)") if $$cref =~ /\G::/;
            return $self->_dq_element($ctx, $cref, '$' . $name, $gap);
        }
        if ($$cref =~ /\G\$(\d+)/gc
                || $$cref =~ /\G\$([!\@&.0<>\]])/gc
                || $$cref =~ /\G\$(\$)(?![\w{\$:])/gc) {
            $gap->("\$$1 followed by a subscript") if $$cref =~ /\G(?:[\[{]|->[\[{])/;
            return _make_var_const($factory, '$' . $1);
        }
        # A caret variable, `$^X`, `$^O`, `$^W`: its name is $^ and one
        # capital letter or underscore.
        if ($$cref =~ /\G\$(\^[A-Z_])/gc) {
            $gap->("\$$1 followed by a subscript") if $$cref =~ /\G(?:[\[{]|->[\[{])/;
            return _make_var_const($factory, '$' . $1);
        }
        if ($$cref =~ /\G\$/gc) {
            my ($next) = $$cref =~ /\G(\^\w|\{\^?\w*|.)/gcs;
            $gap->('$' . ($next // '') . ' (only $name, ${name}, an element of one, $1.., $! $@ $& $. $0 $< $> $] $$ $^X are modelled)');
        }
        if ($$cref =~ /\G\@([a-zA-Z_]\w*(?:::[a-zA-Z_]\w*)*)/gc) {
            my $name = $1;
            $gap->("\@$name followed by a subscript (a slice)")
                if $$cref =~ /\G(?:[\[{]|->)/;
            return _make_var_const($factory, '@' . $name);
        }
        my ($next) = $$cref =~ /\G\@(.)/s;
        $gap->('@' . ($next // ''));
    }

    # After `$name` in a double-quoted string: the variable, or the element
    # its subscripts name -- `[INDEX]`, `{KEY}`, then `[...]`, `{...}`,
    # `->[...]`, `->{...}` as perl continues them. An index is an integer or
    # a `$name`; a key is a bare word, an integer, a `$name` or a
    # 'single-quoted' string. Any other subscript is refused.
    # The code between a subscript's brackets in a double-quoted string, from
    # pos($$cref) (just past the opening bracket) to its matching close,
    # parsed as one Expression; pos is left at the close.
    method _dq_index_code($cref, $open, $var, $gap) {
        my $close = $open eq '[' ? ']' : '}';
        my $start = pos($$cref);
        my $depth = 0;
        while (1) {
            # (in code a backslash is the reference operator, `\(...)`;
            # only `\\` and `\"` are the string's escapes)
            if ($$cref =~ /\G'(?:[^'\\]|\\.)*'/gc || $$cref =~ /\G\\[\\"]/gc
                    || $$cref =~ /\G(?:[^\[\]{}()'\\]|\\(?![\\"]))+/gc) {
                next;
            }
            if ($$cref =~ /\G([\[{(])/gc) { $depth++; next }
            if ($depth == 0 && $$cref =~ /\G(?=\Q$close\E)/) { last }
            if ($$cref =~ /\G[\]})]/gc) {
                $gap->("$var with an unbalanced subscript") if --$depth < 0;
                next;
            }
            $gap->("$var with an unclosed subscript");
        }
        # (the Expression rule starts and ends at a token)
        my $code = substr($$cref, $start, pos($$cref) - $start) =~ s/\A\s+|\s+\z//gr;
        $gap->("$var with an empty subscript") if $code eq '';
        $gap->("$var with a subscript expression (no expression parser is installed to read `$code`)")
            unless defined $expression_parser;
        return $expression_parser->($code)
            // $gap->("$var with a subscript `$code` that is no expression");
    }

    method _dq_element($ctx, $cref, $var, $gap) {
        my $node = _make_var_const($factory, $var);
        my $first = true;
        while (1) {
            my $arrow = $$cref =~ /\G->(?=[\[{])/gc;
            last unless $$cref =~ /\G([\[{])/gc;
            my $open = $1;
            my $style = $open eq '[' ? 'array' : 'hash';
            # `"$x[0]"`, `"$h{k}"`: an element of @x or %h, as outside a
            # string (Subscript); `"$x->[0]"` is through $x.
            $node = _make_var_const($factory, ($style eq 'array' ? '@' : '%') . substr($var, 1))
                if $first && !$arrow && $var =~ /\A\$/;
            $first = false;
            my $index;
            my $close = $open eq '[' ? ']' : '}';
            my $start = pos($$cref);
            if ($$cref =~ /\G\s*(-?\d+)\s*(?=\Q$close\E)/gc) {
                $index = _make_const($factory, $1);
            } elsif ($style eq 'hash' && $$cref =~ /\G\s*(-?[a-zA-Z_]\w*)\s*(?=\Q$close\E)/gc) {
                $index = _make_const($factory, $1);
            } elsif ($style eq 'hash' && $$cref =~ /\G\s*'((?:[^'\\]|\\.)*)'\s*(?=\Q$close\E)/gc) {
                ($index = $1) =~ s/\\(['\\])/$1/g;
                $index = _make_const($factory, $index);
            } else {
                # A `$name` index, perhaps subscripted itself, is the
                # element it names, as before; anything else is code: perl
                # reads the bracketed text as an expression (toke.c
                # intuit_more: outside a pattern, a `[` or `{` after a
                # variable always starts a subscript).
                if ($$cref =~ /\G\s*\$([a-zA-Z_]\w*)/gc) {
                    my $at = pos($$cref);
                    $index = $self->_dq_element($ctx, $cref, '$' . $1, $gap);
                    $$cref =~ /\G\s*/gc;
                    if ($$cref !~ /\G\Q$close\E/) {
                        undef $index;
                        pos($$cref) = $start;
                    }
                }
                $index //= $self->_dq_index_code($cref, $open, $var, $gap);
            }
            $$cref =~ /\G\Q$close\E/gc
                or $gap->("$var with an unclosed subscript");
            $node = $ctx->factory->make('Subscript',
                inputs => [$node, $index, _make_const($factory, $style)]);
        }
        # perl 5.42 (postderef_qq) interpolates `->@*`, `->@[...]`,
        # `->@{...}`, `->$*` and `->$#*` too (not `->%`).
        $gap->("$var with a postfix dereference (->\@ ->\$)")
            if $$cref =~ /\G->(?:\@[*\[{]|\$#?\*)/;
        return $node;
    }

    # One escape in a double-quoted string, the backslash already consumed:
    # the character(s) it stands for. Case modifiers (\u \L \Q ...) and
    # control characters (\cX) are refused by name.
    my %DQ_SIMPLE = (n => "\n", t => "\t", r => "\r", f => "\f", e => "\e", a => "\a");
    method _dq_escape($cref) {
        return $DQ_SIMPLE{$1}              if $$cref =~ /\G([ntrfea])/gc;
        return chr(hex $1)                 if $$cref =~ /\Gx\{\s*([0-9a-fA-F]+)\s*\}/gc;
        return chr(hex($1 // 0))           if $$cref =~ /\Gx([0-9a-fA-F]{1,2})?/gc;
        return chr(oct $1)                 if $$cref =~ /\Go\{([0-7]+)\}/gc;
        return chr(oct $1)                 if $$cref =~ /\G([0-7]{1,3})/gc;
        return chr(hex $1)                 if $$cref =~ /\GN\{U\+([0-9a-fA-F]+)\}/gc;
        # \cX, a control character: X's code with bit 6 flipped (perlop).
        return chr(ord(uc $1) ^ 64)        if $$cref =~ /\Gc([\@-\x5fa-z?])/gc;
        if ($$cref =~ /\G([a-zA-Z])/gc) {
            die "GAP: the escape \\$1 in a double-quoted string has no IR\n";
        }
        return $1 if $$cref =~ /\G(.)/gcs;
        die "GAP: a double-quoted string ending in a lone backslash\n";
    }

    # §19 NumericLiteral — return as Constant
    method NumericLiteral($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        return _make_const($factory, $text);
    }

    # §19 RegexLiteral — return as Constant with regex type
    method RegexLiteral($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        return $factory->make('Constant', const_type => 'regex', value => $text);
    }

    # §20 QualifiedIdentifier — return as Constant
    method QualifiedIdentifier($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        return _make_const($factory, $text);
    }

    # §20 Version — return as Constant
    method Version($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        return _make_const($factory, $text);
    }

    # §20 Block ::= /\{/ _ StatementList? _ /\}/
    # Returns a hashref { stmts => [...], graph => Chalk::IR::Graph, type => $t }
    # where:
    #   - stmts: body statement IR nodes (+ __adjust_body/__phaser_block markers)
    #   - graph: the computation graph accumulated by inner statements
    #     (falls back to a fresh empty Graph if no inner action attached one)
    #   - type:  the union of exit value types - every explicit Return/Unwind
    #     value type, plus the implicit fall-through (final expression's type)
    #     when a fall-through path exists. Empty block yields 'Void'.
    method Block($ctx) {
        my @stmts;
        for my $val (_collect_ir_values($ctx)) {
            if (ref($val) eq 'ARRAY') {
                push @stmts, $val->@*;
            } elsif ($val isa Chalk::IR::Node) {
                push @stmts, $val;
            } elsif (ref($val) eq 'HASH'
                    && (exists $val->{__adjust_body}
                        || exists $val->{__phaser_block})) {
                push @stmts, $val;
            }
        }

        # Collect exit-value types by walking our own SA Context subtree for
        # Return/Unwind IR foci. Inner method/sub/anonymous-sub bodies are
        # skipped: their returns belong to that nested scope, not to us.
        my %exit_types;
        my $ctx_addr = refaddr($ctx);
        my @walk = ($ctx);
        while (my $node = pop @walk) {
            my $rule = $node->rule();
            if (defined $rule
                    && refaddr($node) != $ctx_addr
                    && ($rule eq 'AnonymousSub'
                        || $rule eq 'SubroutineDefinition'
                        || $rule eq 'MethodDefinition')) {
                next;
            }
            my $f = $node->extract();
            if (defined $f && blessed($f)
                    && ($f isa Chalk::IR::Node::Return
                        || $f isa Chalk::IR::Node::Unwind)) {
                my $val_in = $f->value;
                my $t = _classify_value_type($val_in);
                $exit_types{$t}++ if defined $t;
                next;
            }
            push @walk, $node->children->@*;
        }

        # Fall-through contribution: when the last top-level statement is
        # neither a Return nor an Unwind, the block also exits with that
        # expression's value. Classify the last IR node's type directly;
        # TI's Block.type is unavailable here because TI prunes at
        # ExpressionStatement boundaries (see _is_completed_sub_expr).
        my $has_fall = !@stmts
            || !(blessed($stmts[-1])
                && ($stmts[-1] isa Chalk::IR::Node::Return
                    || $stmts[-1] isa Chalk::IR::Node::Unwind));
        if ($has_fall && @stmts) {
            my $fall_t = _classify_value_type($stmts[-1]);
            $exit_types{$fall_t}++ if defined $fall_t;
        }

        my @types = sort keys %exit_types;
        my $type;
        if (!@types) {
            $type = 'Void';
        } elsif (@types == 1) {
            $type = $types[0];
        } else {
            $type = join('|', @types);
        }

        my $graph = $ctx->graph() // Chalk::IR::Graph->new;

        # Control-chain post-processing: rebuild side-effect nodes in
        # source order so each one's inputs[0] points at the previous
        # side-effect node (or Start for the first). The action layer
        # cannot chain across sibling statements because Scope.control
        # does not propagate sibling-to-sibling within a StatementList -
        # _merge_scope only fires at the parent rule's multiply, which
        # is too late for the child action to see. See
        # phase_3a_migration_cross_stmt_scope.md.
        my $start = $graph->start() // $factory->make('Start');
        $graph->merge($start);
        my $current_control = $start;
        # When the rebuild is disabled (Phase 2 Step A test instrumentation),
        # skip every control rewrite/rewire so the test observes the chain
        # the during-parse threading built on its own. Node-into-graph merges
        # still run unconditionally so reachability walks see the statements.
        my $do_rewrite = $_control_rebuild_enabled;
        my %seen_short_circuit;
        for my $i (0..$#stmts) {
            my $s = $stmts[$i];
            next unless blessed($s);
            if ($s isa Chalk::IR::Node::VarDecl
                    || $s isa Chalk::IR::Node::ListAssign) {
                # Control is a hash-excluded control_in decoration, so this
                # is a plain mutation — no make/unmerge/merge identity churn.
                $graph->merge($s);
                my $existing_ctrl = $s->control_in;
                if ($do_rewrite
                        && (!defined $existing_ctrl
                        || refaddr($existing_ctrl) != refaddr($current_control))) {
                    $s->set_control_in($current_control);
                }
                $current_control = $s;
            } elsif ($s isa Chalk::IR::Node::Return
                        || $s isa Chalk::IR::Node::Unwind) {
                # Return/Unwind also need their control predecessor updated
                # to the current chain tail. The ReturnStatement action sees
                # only its own multiply context and falls back to Start.
                # Control is a hash-excluded control_in decoration, so this
                # is a plain mutation — no identity churn. The node is
                # seeded into the graph by _finalize_body_graph's @returns
                # walk, so no merge() here (which would key it by
                # content_hash and collide with the id-keyed seed).
                my $existing_ctrl = $s->control_in;
                if ($do_rewrite
                        && (!defined $existing_ctrl
                        || refaddr($existing_ctrl) != refaddr($current_control))) {
                    $s->set_control_in($current_control);
                }
                # Return/Unwind terminate the chain - don't advance control.
            } elsif ($s isa Chalk::IR::Node
                        && exists $Chalk::IR::NodeFactory::STATEMENT_EFFECT_OPS{ $s->operation }) {
                # Statement-position side-effect node. The op set is the
                # shared %STATEMENT_EFFECT_OPS table in NodeFactory — the
                # same ops the factory gives per-call identity. Constructed
                # by its action (CallExpression, AssignmentExpression,
                # TryCatchStatement, etc.) without a control input
                # field set, and sometimes without ever being merged
                # into a graph. Thread it into the effect chain via the
                # late-binding control_in setter inherited from Chalk::IR::Node;
                # merge into the graph so $graph->nodes and reachability
                # walks see it.
                $graph->merge($s);
                if ($do_rewrite
                        && (!defined $s->control_in
                        || refaddr($s->control_in) != refaddr($current_control))) {
                    $s->set_control_in($current_control);
                }
                $current_control = $s;
            } elsif ($s isa Chalk::IR::Node
                        && $SHORT_CIRCUIT_STATEMENT_OPS{ $s->operation }) {
                # `open(...) or die`, `$x and print ...`: a logical operator
                # evaluated for the effects of its operands. It is a value
                # node, but at statement position it is the statement: on
                # the chain, or the scheduler never reaches it and it is
                # dropped. It is hash-consed by content, so one node cannot
                # be two statements of the same body.
                die "GAP: two identical short-circuit statements in one block share one IR node\n"
                    if $seen_short_circuit{ refaddr($s) }++;
                $graph->merge($s);
                if ($do_rewrite
                        && (!defined $s->control_in
                        || refaddr($s->control_in) != refaddr($current_control))) {
                    $s->set_control_in($current_control);
                }
                $current_control = $s;
            } elsif ($s isa Chalk::IR::Node::If
                        || $s isa Chalk::IR::Node::Loop) {
                # CFG control-flow statement. Its control input lives
                # in inputs[0] (set at construction by the corresponding
                # action to the parsing-time scope.control). Rewire it
                # to the current chain tail if they disagree; advance
                # past the post-construct Region which the action
                # stashed on the node via set_region().
                my $existing_ctrl = $s->inputs->[0];
                if ($do_rewrite
                        && (!defined $existing_ctrl
                        || refaddr($existing_ctrl) != refaddr($current_control))) {
                    $s->set_control_in($current_control);
                }
                $current_control = $s->region // $s;
            }
        }

        # Suppress the body's control_head from propagating outward. The Block
        # action fires as a sub-rule of IfStatement/WhileStatement/ForStatement/
        # ForeachStatement/TryCatch. Each of those actions must read the
        # control_head that was current BEFORE the block body ran (i.e. the
        # statement immediately preceding the control-flow node), not the body
        # tail. Publishing Start here makes _mul_ctx in the enclosing rule's
        # item prefer the enclosing item's accumulated control_head over the
        # Block's result (right=Start loses to left=non-Start in _mul_ctx).
        # For top-level method/sub bodies, the enclosing action (MethodDefinition,
        # SubroutineDefinition, etc.) does not read control_head, so this is safe.
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            $sa->update_control_head($start);
        }

        return {
            stmts => \@stmts,
            graph => $graph,
            type  => $type,
        };
    }

    # §18 Variable — resolve from scope if available, else Constant
    method Variable($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        return _resolve_from_scope($ctx, $sa, $text, $factory)
            // $factory->make('Constant', const_type => 'variable', value => $text);
    }

    # §16 IndirectHandle ::= /(?=lookahead)/ ScalarVariable — print's
    # filehandle: the variable itself.
    method IndirectHandle($ctx) {
        my ($var) = grep { $_ isa Chalk::IR::Node } _collect_ir_values($ctx);
        return $var;
    }

    # §18 ScalarVariable — resolve from scope if available, else Constant
    method ScalarVariable($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        return _resolve_from_scope($ctx, $sa, $text, $factory)
            // $factory->make('Constant', const_type => 'variable', value => $text);
    }

    # §18 ArrayVariable — resolve from scope if available, else Constant
    method ArrayVariable($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        return _resolve_from_scope($ctx, $sa, $text, $factory)
            // $factory->make('Constant', const_type => 'variable', value => $text);
    }

    # §18 HashVariable — resolve from scope if available, else Constant
    method HashVariable($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        return _resolve_from_scope($ctx, $sa, $text, $factory)
            // $factory->make('Constant', const_type => 'variable', value => $text);
    }

    # §13 QwLiteral — return array of Constants
    method QwLiteral($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        if ($text =~ /^qw\s*\(([^)]*)\)$/) {
            my @words = split /\s+/, $1;
            @words = grep { $_ ne '' } @words;
            return [map { _make_const($factory, $_) } @words];
        }
        return [];
    }

    # §8 VariableDeclaration ::= /my\b/ WS Variable
    #                          | /my\b/ WS Variable _ /=/ _ Expression
    #                          | /my\b/ WS VariableList _ /=/ _ Expression
    # Returns Constructor:VarDecl with variable name and optional initializer
    # §8 VariableDeclaration ::= /(?:my|our|state|local|field)\b/ WS Variable AttributeList?
    # For 'field' declarator: returns Constructor:FieldDecl with attributes.
    # For other declarators: returns Constructor:VarDecl.
    # Default values are handled by AssignmentExpression wrapping the declaration.
    method VariableDeclaration($ctx) {
        # The list form `my ($a, @b)`: every name is declared, and an
        # assignment to it is a list assignment (AssignmentExpression).
        my ($declarator, $is_list) = ($ctx->scanned_text() // '')
            =~ /\A\s*(my|our|state|local|field)\b\s*(\()?/;
        return $self->_list_declaration($ctx, $declarator) if $is_list;

        my @leaves = _collect_ir_leaves($ctx);
        my $is_field = false;
        my $var_name;
        my @attributes;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();

            # Declarator keyword is a raw string from the terminal scan
            if (!ref($focus) && defined $focus && $focus eq 'field') {
                $is_field = true;
                next;
            }

            if ($focus isa Chalk::IR::Node::Constant
                    && defined $focus->value()
                    && $focus->value() =~ /^[\$\@\%]/) {
                # Variable name (starts with sigil)
                $var_name //= $focus;
            } elsif (ref($focus) eq 'ARRAY') {
                # AttributeList returns arrayref of attribute hashrefs
                for my $attr ($focus->@*) {
                    if (ref($attr) eq 'HASH') {
                        push @attributes, $attr;
                    }
                }
            }
        }

        return undef unless defined $var_name;

        if ($is_field) {
            return Chalk::IR::FieldInfo->new(
                name       => $var_name->value(),
                attributes => \@attributes,
            );
        }

        # Side-effect-shaped: inputs[0]=name, [1]=init. Control flows
        # through the control_in decoration — the previous side-effect
        # node, or a fresh Start if this is the first.
        my $control = $ctx->control_head // $factory->make('Start');
        # (`state $n`, `our $g`, `local $v`: the declarator is the node's
        # scope -- each is a different declaration from `my`)
        my $var_decl = $ctx->factory->make('VarDecl',
            scope        => $declarator,
            inputs       => [$var_name, undef],
        );
        $var_decl->set_control_in($control);

        # Get or create the in-flight graph. If no inner action has yet
        # published one (e.g., this is the first side-effect in a body),
        # allocate a fresh Chalk::IR::Graph here and publish it upward
        # via update_graph so subsequent siblings/Block see the same one.
        my $graph = $ctx->graph() // Chalk::IR::Graph->new;
        # Seed Start so $graph->start() finds it via cache scan rather
        # than relying on inputs() walks (which only nodes() does).
        if ($control->operation() eq 'Start') {
            $graph->merge($control);
        }
        $graph->merge($var_decl);

        # Update scope: bind variable to the VarDecl and advance control
        # so subsequent side-effect actions chain after this one. Publish
        # the graph so it propagates up to Block / MethodDefinition.
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            my $scope = _ctx_scope($ctx);
            if (defined $scope) {
                $sa->update_scope($scope->define($var_name->value(), $var_decl));
                $sa->update_control_head($var_decl);
            }
            $sa->update_graph($graph);
        }

        return $var_decl;
    }

    # A list declaration, `my ($a, $b)`: a ListAssign over the names with
    # no initializer yet, on the control chain where a VarDecl would be.
    method _list_declaration($ctx, $declarator) {
        die "GAP: a parenthesized field list (field (...)) is not Perl and has no IR\n"
            if $declarator eq 'field';
        my ($names) = grep { ref($_) eq 'ARRAY' } _collect_ir_values($ctx);
        return undef unless defined $names && $names->@*;

        my $control = $ctx->control_head // $factory->make('Start');
        my $decl = $ctx->factory->make('ListAssign',
            scope  => $declarator,
            inputs => [$names, undef],
        );
        $decl->set_control_in($control);
        $self->_publish_list_declaration($ctx, $decl, undef);
        return $decl;
    }

    # Bind each of a ListAssign's names to it, put it on the graph in place
    # of $replaces (the bare declaration an assignment refines), and make it
    # the control head.
    method _publish_list_declaration($ctx, $decl, $replaces) {
        my $control = $decl->control_in;
        my $graph = $ctx->graph() // Chalk::IR::Graph->new;
        $graph->merge($control) if defined $control && $control->operation() eq 'Start';
        $graph->unmerge($replaces) if defined $replaces;
        $graph->merge($decl);
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        return unless defined $sa;
        my $scope = _ctx_scope($ctx);
        if (defined $scope) {
            # (an undef placeholder declares nothing)
            $scope = $scope->define($_->value(), $decl)
                for grep { ($_->const_type() // '') ne 'undef' } $decl->names()->@*;
            $sa->update_scope($scope);
            $sa->update_control_head($decl);
        }
        $sa->update_graph($graph);
    }

    # §13 ParenExpr — transparent
    # §13 CircumfixDeref ::= /@\{/ _ Expression _ /\}/ | /%\{/ _ Expression _ /\}/
    # The aggregate the expression refers to: a PostfixDeref, as EXPR->@*
    # and EXPR->%* build.
    method CircumfixDeref($ctx) {
        my ($sigil) = ($ctx->scanned_text() // '') =~ /\A\s*([\@%])/;
        my ($target) = grep { $_ isa Chalk::IR::Node } _collect_ir_values($ctx);
        return undef unless defined $sigil && defined $target;
        my $sigil_node = _make_const($factory, $sigil);
        return $ctx->factory->make('PostfixDeref',
            sigil  => $sigil,
            inputs => [$target, $sigil_node],
        );
    }

    method ParenExpr($ctx) {
        my @values = _collect_ir_values($ctx);
        for my $val (@values) {
            if ($val isa Chalk::IR::Node::ExpressionList) {
                # Multi-element paren: return items as arrayref (hash init, etc.)
                return $val->items();
            }
            return $val if $val isa Chalk::IR::Node;
            return $val if ref($val) eq 'ARRAY';
        }
        # `()` is the empty list, a value: `$c ? 'x' : ()` has three operands.
        # Returning nothing here made the ternary drop to its condition.
        return $ctx->factory->make('ExpressionList', inputs => [[]])
            if ($ctx->scanned_text() // '') =~ /\A\s*\(\s*\)\s*\z/;
        return undef;
    }

    # §13 ArrayConstructor ::= /\[/ _ ExpressionList? _ /\]/
    # Returns Constructor:ArrayRefExpr
    method ArrayConstructor($ctx) {
        my @values = _collect_ir_values($ctx);
        my @elements;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node::ExpressionList) {
                push @elements, $val->items()->@*;
            } elsif (ref($val) eq 'ARRAY') {
                push @elements, $val->@*;
            } elsif ($val isa Chalk::IR::Node) {
                push @elements, $val;
            }
        }
        return $ctx->factory->make('ArrayLiteral',
            inputs       => [\@elements],
        );
    }

    # §13 HashConstructor ::= /\{/ _ ExpressionList? _ /\}/
    # Returns Constructor:HashRefExpr
    method HashConstructor($ctx) {
        my @values = _collect_ir_values($ctx);
        my @pairs;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node::ExpressionList) {
                push @pairs, $val->items()->@*;
            } elsif (ref($val) eq 'ARRAY') {
                push @pairs, $val->@*;
            } elsif ($val isa Chalk::IR::Node) {
                push @pairs, $val;
            }
        }
        return $ctx->factory->make('HashLiteral',
            inputs       => [\@pairs],
        );
    }

    # §13 AnonymousSub ::= /sub\b/ _ Signature? _ Block
    # Returns Constructor:AnonSubExpr
    method AnonymousSub($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my @params;
        my $body;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if (ref($focus) eq 'ARRAY') {
                if (defined $rule && ($rule eq 'Signature' || $rule eq 'SignatureParams')) {
                    @params = $focus->@*;
                } elsif (!defined $body) {
                    $body = $focus;
                }
            }
        }

        $body //= [];

        return $ctx->factory->make('AnonSub',
            inputs       => [\@params, $body],
        );
    }

    # §14 UnaryExpression ::= /[!\\-]/ _ Expression
    #                       | /not\b/ WS Expression
    # Returns Constructor:UnaryExpr with op and operand
    method UnaryExpression($ctx) {
        my $text = $ctx->scanned_text();
        # `undef $x`, `undef($x)`: the scalar becomes undef -- for a scalar
        # the same as `$x = undef`, as B::SoN lowers it. Of an aggregate it
        # empties the container (`@a = undef` is one undef element), a
        # different operation; of anything else, unmodelled.
        if ($text =~ /\A\s*undef\b\s*(\()?\s*(.*?)\s*(?(1)\))\s*\z/s) {
            my $operand_text = $2;
            die "GAP: undef of an aggregate ($operand_text: emptying the container) has no IR\n"
                if $operand_text =~ /\A[\@%]/;
            die "GAP: undef of something other than a scalar variable ($operand_text) has no IR\n"
                unless $operand_text =~ /\A(\$(?:::)?[a-zA-Z_]\w*(?:::\w+)*)\z/;
            my $var = _make_var_const($factory, $1);
            my $op  = _make_const($factory, '=');
            my $assign = $ctx->factory->make('Assign',
                inputs => [$op, $var, _make_keyword_const($factory, 'undef')],
                left   => $var,
                right  => _make_keyword_const($factory, 'undef'),
            );
            my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
            my $scope = _ctx_scope($ctx);
            $sa->update_scope($scope->define($var->value(), $assign)) if defined $sa && defined $scope;
            return $assign;
        }
        my $op;
        if ($text =~ /^\s*(!)/) {
            $op = $1;
        } elsif ($text =~ /^\s*(-)/) {
            $op = $1;
        } elsif ($text =~ /^\s*(not)\b/) {
            $op = $1;
        } elsif ($text =~ /^\s*(\\)/) {
            $op = $1;
        }

        my @values = _collect_ir_values($ctx);
        my $operand;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node) {
                $operand = $val;
                last;
            }
        }

        return undef unless defined $op && defined $operand;

        my $op_node  = _make_const($factory, $op);
        my $op_str   = $op_node->value();
        my $unop_type = $UNOP_MAP{$op_str} // die "Unknown unary op: $op_str";
        return $ctx->factory->make($unop_type,
            inputs       => [$op_node, $operand],
            operand      => $operand,
        );
    }

    # §15 BinaryExpression ::= Expression _ BinaryOp _ Expression
    # For =~ with regex, produces RegexMatch or RegexSubst.
    # Otherwise produces BinaryExpr.
    method BinaryExpression($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $left;
        my $op;
        my $right;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if (!defined $left && $focus isa Chalk::IR::Node) {
                $left = $focus;
            } elsif (defined $left && !defined $op
                    && $focus isa Chalk::IR::Node::Constant) {
                # BinaryOp returns a Constant with the operator
                $op = $focus;
            } elsif (defined $op && $focus isa Chalk::IR::Node) {
                $right //= $focus;
            }
        }

        return undef unless defined $left && defined $op;

        my $op_val = $op->value();

        # Handle =~ with regex
        if ($op_val eq '=~' && defined $right
                && $right isa Chalk::IR::Node::Constant
                && defined $right->value()) {
            my $pat = $right->value();
            if ($pat =~ m{^s/}) {
                # s/pat/repl/flags
                if ($pat =~ m{^s/((?:[^/\\]|\\.)*)/((?:[^/\\]|\\.)*)/([\w]*)$}) {
                    my $flags_node = _make_const($factory, $3);
                    my $flags_str  = (defined $flags_node ? $flags_node->value() : '') // '';
                    my $regex_subst = $ctx->factory->make('RegexSubst',
                        flags        => $flags_str,
                        inputs       => [$left, _make_const($factory, $1), _make_const($factory, $2), $flags_node],
                    );
                    return $regex_subst;
                }
            } else {
                # /pattern/flags or m/pattern/flags
                my $flags_node = _make_const($factory, '');
                my $flags_str  = (defined $flags_node ? $flags_node->value() : '') // '';
                return $ctx->factory->make('RegexMatch',
                    flags        => $flags_str,
                    inputs       => [$left, $right, $flags_node],
                );
            }
        }

        my $op_str    = $op->value();
        my $binop_type = $BINOP_MAP{$op_str} // die "Unknown binary op: $op_str";
        return $ctx->factory->make($binop_type,
            inputs       => [$op, $left, $right],
            left         => $left,
            right        => $right,
        );
    }

    # §15 BinaryOp — returns the operator as a Constant
    method BinaryOp($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        return _make_const($factory, $text);
    }

    # §16 PostfixExpression ::= Atom PostfixOp*
    # Chains invocant into MethodCall, Subscript, PostfixDeref
    method PostfixExpression($ctx) {
        my @values = _collect_ir_values($ctx);

        # Collect the base expression and any postfix operations
        my $base;
        my @postfix_ops;

        for my $val (@values) {
            next unless $val isa Chalk::IR::Node;
            if (!defined $base) {
                $base = $val;
            } else {
                push @postfix_ops, $val;
            }
        }

        return undef unless defined $base;

        # Chain postfix operations by setting invocant/target
        my $result = $base;
        for my $op (@postfix_ops) {
            if ($op isa Chalk::IR::Node::Call && $op->dispatch_kind() eq 'method') {
                $result = $ctx->factory->make('Call',
                    dispatch_kind => 'method',
                    name          => $op->inputs()->[1]->value(),
                    inputs        => [$result, $op->inputs()->[1], $op->inputs()->[2]],
                );
            } elsif ($op isa Chalk::IR::Node::Subscript) {
                # Push subscript inside exists/delete BuiltinCall so the
                # argument includes the full subscript chain:
                #   SubscriptExpr(BuiltinCall(exists, [$chart]), $pos)
                #   → BuiltinCall(exists, [SubscriptExpr($chart, $pos)])
                if ($result isa Chalk::IR::Node::Call
                        && $result->dispatch_kind() eq 'builtin') {
                    my $bname = $result->inputs()->[0]->value();
                    if ($bname eq 'exists' || $bname eq 'delete') {
                        my @args = $result->inputs()->[1]->@*;
                        my $inner_target = $args[-1];
                        $args[-1] = $ctx->factory->make('Subscript',
                            inputs       => [$inner_target, $op->inputs()->[1], $op->inputs()->[2]],
                        );
                        $result = $ctx->factory->make('Call',
                            dispatch_kind => 'builtin',
                            name          => $result->inputs()->[0]->value(),
                            inputs        => [$result->inputs()->[0], \@args],
                        );
                        next;
                    }
                }
                $result = $ctx->factory->make('Subscript',
                    inputs       => [$result, $op->inputs()->[1], $op->inputs()->[2]],
                );
            } elsif ($op isa Chalk::IR::Node::PostfixDeref) {
                my $s = $op->inputs()->[1];
                $result = $ctx->factory->make('PostfixDeref',
                    sigil        => (ref($s) ? $s->value() : $s),
                    inputs       => (ref($s) ? [$result, $s] : [$result]),
                );
            }
        }

        return $result;
    }

    # §16 MethodCall ::= Expression _ /->/ _ QualifiedIdentifier _ /\(/ _ ExpressionList? _ /\)/
    #                  | Expression _ /->/ _ QualifiedIdentifier
    #                  | Expression _ /->/ _ ScalarVariable _ /\(/ _ ExpressionList? _ /\)/
    #                  | Expression _ /->/ _ ScalarVariable
    # Returns Constructor:MethodCallExpr with invocant from child Expression
    method MethodCall($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $invocant;
        my $method_name;
        my @args;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if (!defined $method_name
                    && $focus isa Chalk::IR::Node::Constant
                    && defined $rule
                    && $rule eq 'QualifiedIdentifier') {
                $method_name = $focus;
            } elsif (!defined $method_name
                    && $focus isa Chalk::IR::Node) {
                # Leaves before QualifiedIdentifier are the invocant expression
                $invocant = $focus;
            } elsif (defined $method_name) {
                if ($focus isa Chalk::IR::Node::ExpressionList) {
                    push @args, $focus->items()->@*;
                } elsif (ref($focus) eq 'ARRAY') {
                    push @args, $focus->@*;
                } elsif ($focus isa Chalk::IR::Node) {
                    push @args, $focus;
                }
            }
        }

        return undef unless defined $method_name;

        # Note: Call->target (the resolved MOP::Method handle) is set by
        # ClassBlock's post-pass after the surrounding class registers
        # all of its methods on the MOP. By the time this MethodCall
        # action runs, the enclosing ClassBlock hasn't yet completed, so
        # find_method() would miss the callee in same-class self-calls.
        return $ctx->factory->make('Call',
            dispatch_kind => 'method',
            name          => $method_name->value(),
            inputs        => [$invocant, $method_name, \@args],
        );
    }

    # §16 Subscript ::= Expression _ /->/ _ /\[/ _ Expression _ /\]/
    #                 | Expression _ /->/ _ /\{/ _ Expression _ /\}/
    #                 | Expression _ /->/ _ /\(/ _ ExpressionList? _ /\)/
    #                 | Expression _ /\[/ _ Expression _ /\]/
    #                 | Expression _ /\{/ _ Expression _ /\}/
    # Returns Constructor:SubscriptExpr with target from first child Expression
    # The aggregate a subscript's text names when it is one arrowless
    # subscript straight after a scalar-sigil variable name -- `$x[...]` is
    # @x, `$h{...}` is %h -- else undef.
    my sub _arrowless_aggregate($text, $style) {
        return undef unless $text =~ /\A\s*\$((?:::)?[a-zA-Z_]\w*(?:::[a-zA-Z_]\w*)*)\s*([\[{])/;
        my ($name, $open) = ($1, $2);
        return undef if ($open eq '[') != ($style eq 'array');
        # the bracket after the name must be the one that closes the text
        my $at = $+[2];
        my $depth = 1;
        pos($text) = $at;
        while ($depth && $text =~ /\G(?:'(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|([\[{(])|([\]})])|[^\[\]{}()'"]+)/gc) {
            $depth++ if defined $1;
            $depth-- if defined $2;
        }
        return undef if $depth || $text !~ /\G\s*\z/;
        return ($style eq 'array' ? '@' : '%') . $name;
    }

    method Subscript($ctx) {
        my $text = $ctx->scanned_text();
        # Determine style by the LAST bracket type in the scanned text.
        # For chained subscripts like $chart->[$pos]{$core_id}, the Subscript
        # action processes the outermost subscript (the last bracket pair).
        # Paren subscripts like $f->($arg) are coderef calls (style "call").
        my $style = ($text =~ /\]$/) ? 'array'
                  : ($text =~ /\)$/) ? 'call'
                  :                    'hash';

        my @values = _collect_ir_values($ctx);
        my $target;
        my $index;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node) {
                if (!defined $target) {
                    $target = $val;
                } elsif (!defined $index) {
                    $index = $val;
                    last;
                }
            } elsif ($val isa Chalk::IR::Node::ExpressionList && $style eq 'call' && !defined $index) {
                # ExpressionList IR node — unwrap items as call arguments
                $index = $val->items();
                last;
            } elsif (ref($val) eq 'ARRAY' && $style eq 'call' && !defined $index) {
                # Legacy arrayref path — capture as call arguments
                $index = $val;
                last;
            }
        }

        # `@{$r}[0]` and `%{$h}{a}` are slices of the aggregate, not an
        # element of it: the target is the circumfix deref's PostfixDeref.
        die "GAP: a slice of a circumfix dereference (\@{...}[...], %{...}{...}) has no IR here\n"
            if $style ne 'call' && $target isa Chalk::IR::Node::PostfixDeref
                && ($target->sigil() // '') =~ /\A[\@%]\z/
                && $text =~ /\A\s*[\@%]\{/;
        # `$x[0]` and `$h{k}` (no arrow) are elements of @x and %h -- not of
        # what $x or $h hold, which is `$x->[0]`. As on B::SoN's wire, the
        # target is then the aggregate itself: `$_[0]` indexes @_.
        if ($style ne 'call') {
            my $agg = _arrowless_aggregate($text, $style);
            $target = _make_var_const($factory, $agg) if defined $agg;
        }
        return $ctx->factory->make('Subscript',
            inputs       => [$target, $index, _make_const($factory, $style)],
        );
    }


    # §16 PostfixDeref ::= Expression _ /->/ _ /@\*/
    #                     | Expression _ /->/ _ /%\*/
    #                     | Expression _ /->/ _ /\$\*/
    #                     | Expression _ /->/ _ /\$#\*/
    #                     | Expression _ /->/ _ /@/ /\[/ _ ExpressionList _ /\]/
    #                     | Expression _ /->/ _ /@/ /\{/ _ ExpressionList _ /\}/
    #                     | Expression _ /->/ _ /%/ /\[/ _ ExpressionList _ /\]/
    #                     | Expression _ /->/ _ /%/ /\{/ _ ExpressionList _ /\}/
    # Returns PostfixDeref with target from child Expression; a slice
    # (->@[...] ->@{...}) is a Slice of that deref, its indices first and
    # the aggregate last (B::SoN's order).
    method PostfixDeref($ctx) {
        my @leaves = _collect_ir_leaves($ctx);

        # The target is the first IR leaf; the operator is what follows its
        # text (the index list may itself hold a `->@*` or `->@[`).
        my ($target_leaf) = grep { $_->extract() isa Chalk::IR::Node } @leaves;
        my $target = defined $target_leaf ? $target_leaf->extract() : undef;
        my $text = $ctx->scanned_text();
        my $op_text = defined $target_leaf
            ? substr($text, length($target_leaf->scanned_text()))
            : $text;
        my ($op) = $op_text =~ /\A\s*->\s*(\@\*|%\*|\$#\*|\$\*|[\@%][\[\{])/;
        $op //= '@*';

        if ($op =~ /\A([\@%])([\[\{])\z/) {
            my ($sigil, $bracket) = ($1, $2);
            my $kind = $bracket eq '[' ? 'array' : 'hash';
            die "GAP: a postfix key/value slice (->%$bracket...) has no IR node\n"
                if $sigil eq '%';
            my @indices;
            for my $leaf (@leaves) {
                next if refaddr($leaf) == refaddr($target_leaf);
                my $val = $leaf->extract();
                if ($val isa Chalk::IR::Node::ExpressionList) {
                    push @indices, $val->items()->@*;
                } elsif ($val isa Chalk::IR::Node) {
                    push @indices, $val;
                }
            }
            my $deref_sigil = $kind eq 'array' ? '@' : '%';
            my $aggregate = $ctx->factory->make('PostfixDeref',
                sigil        => $deref_sigil,
                inputs       => [$target, _make_const($factory, $deref_sigil)],
            );
            my $slice = $ctx->factory->make('Slice',
                inputs       => [@indices, $aggregate],
            );
            $slice->set_kind($kind);
            return $slice;
        }

        my $sigil = $op eq '$#*' ? '$#' : substr($op, 0, 1);
        my $sigil_node = _make_const($factory, $sigil);

        return $ctx->factory->make('PostfixDeref',
            sigil        => $sigil_node->value(),
            inputs       => [$target, $sigil_node],
        );
    }

    # §16 PostfixIncDec ::= Expression _ /\+\+/ | Expression _ /--/
    # Emit as CompoundAssign(+=, target, 1) or CompoundAssign(-=, target, 1).
    method PostfixIncDec($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $target;
        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            if (defined $focus && $focus isa Chalk::IR::Node) {
                $target //= $focus;
            }
        }
        return undef unless defined $target;
        my $scanned = $ctx->scanned_text() // '';
        my $op_str = ($scanned =~ /--/) ? '-=' : '+=';
        my $op_node  = $factory->make('Constant', value => $op_str,  const_type => 'string');
        my $one_node = $factory->make('Constant', value => '1',      const_type => 'number');
        return $ctx->factory->make('CompoundAssign',
            op           => $op_node,
            inputs       => [$op_node, $target, $one_node],
        );
    }

    # §16 PreIncDec ::= /\+\+/ _ Expression | /--/ _ Expression
    # Mirror of PostfixIncDec: emit CompoundAssign(+=/-=, target, 1).
    # Pre/post distinction is elided here (both become CompoundAssign); a typed
    # PreIncrement/PostIncrement node distinction is deferred to a future pass.
    method PreIncDec($ctx) {
        my $scanned = $ctx->scanned_text() // '';
        my $op_str = ($scanned =~ /--/) ? '-=' : '+=';
        my @leaves = _collect_ir_leaves($ctx);
        my $target;
        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            if (defined $focus && $focus isa Chalk::IR::Node) {
                $target //= $focus;
            }
        }
        return undef unless defined $target;
        my $op_node  = $factory->make('Constant', value => $op_str,  const_type => 'string');
        my $one_node = $factory->make('Constant', value => '1',      const_type => 'number');
        return $ctx->factory->make('CompoundAssign',
            op           => $op_node,
            inputs       => [$op_node, $target, $one_node],
        );
    }

    # §17 TernaryExpression ::= Expression _ /\?/ _ Expression _ /:/ _ Expression
    # Returns Constructor:TernaryExpr
    method TernaryExpression($ctx) {
        my @values = _collect_ir_values($ctx);
        my @ir_nodes;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node) {
                push @ir_nodes, $val;
            }
        }

        # Should have exactly 3 IR nodes: condition, true_expr, false_expr
        return undef unless @ir_nodes >= 3;

        return $ctx->factory->make('TernaryExpr',
            inputs       => [$ir_nodes[0], $ir_nodes[1], $ir_nodes[2]],
        );
    }

    # §17 AssignmentExpression ::= Expression _ AssignOp _ Expression
    # Simple '=' returns undef (handled by VariableDeclaration).
    # Compound assignment (.=, //=, etc.) returns CompoundAssign.
    method AssignmentExpression($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $target;
        my $op;
        my $value;
        my $list_replaces;    # the bare node a list assignment supersedes
        my $elem_targets;     # a list assignment's targets, some not variables

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();

            # `($a, $b) = ...`: the left side is a parenthesized list of
            # variables, assigned as a list. It is a ListAssign that
            # declares nothing (scope '').
            if (!defined $target && ref($focus) eq 'ARRAY') {
                my @names = map { _declared_name_const($factory, $_) } $focus->@*;
                if (grep { !defined } @names) {
                    # `( $b->{cur}, undef, $x ) = LIST`: some target is an
                    # element (or a placeholder). B::SoN's wire spells it an
                    # Assign of N targets then the values (targets => N):
                    # built below once the value is in hand.
                    $elem_targets = [ map {
                        my $n = _declared_name_const($factory, $_);
                        defined $n ? $n
                        : (blessed($_) && ($_ isa Chalk::IR::Node::Subscript
                                || $_ isa Chalk::IR::Node::PostfixDeref
                                || ($_ isa Chalk::IR::Node::Constant && ($_->const_type() // '') eq 'undef')))
                            ? $_
                        : die "GAP: a list assignment to something other than variables, elements and undef has no IR\n"
                    } $focus->@* ];
                    $target = $focus;
                    next;
                }
                $target = $ctx->factory->make('ListAssign', scope => '', inputs => [\@names, undef]);
                $target->set_control_in($ctx->control_head // $factory->make('Start'));
                next;
            }
            if (!defined $target
                    && ($focus isa Chalk::IR::Node
                        || $focus isa Chalk::IR::FieldInfo)) {
                $target = $focus;
            } elsif (defined $target && !defined $op
                    && $focus isa Chalk::IR::Node::Constant) {
                $op = $focus;
            } elsif (defined $op && $focus isa Chalk::IR::Node) {
                $value //= $focus;
            } elsif (defined $op && ref($focus) eq 'ARRAY') {
                # ParenExpr/ExpressionList returns an arrayref for (k => v, ...)
                $value //= $focus;
            }
        }

        return undef unless defined $target && defined $op;

        if (defined $elem_targets) {
            die "GAP: a compound assignment to a list has no IR\n" unless $op->value() eq '=';
            return undef unless defined $value;
            my @values = ref($value) eq 'ARRAY' ? $value->@*
                : $value isa Chalk::IR::Node::ExpressionList ? $value->items()->@*
                : ($value);
            return $ctx->factory->make('Assign',
                targets => scalar $elem_targets->@*,
                inputs  => [ $elem_targets->@*, @values ],
            );
        }

        # `($a) = LIST` and `(my $a) = LIST`: one parenthesized variable is
        # still a list assignment (the first element, not the count).
        if (($ctx->scanned_text() // '') =~ /\A\s*\(\s*(?:(my|our|state|local)\s+)?[\$\@%][\w:]+\s*\)\s*[^\s=]*=/
                && !($target isa Chalk::IR::Node::ListAssign)) {
            my $declarator = $1 // '';
            my $name = _declared_name_const($factory, $target)
                // die "GAP: a parenthesized assignment target that is not a variable has no IR\n";
            my $bare = $target isa Chalk::IR::Node::VarDecl ? $target : undef;
            $target = $ctx->factory->make('ListAssign', scope => $declarator, inputs => [[$name], undef]);
            $target->set_control_in(defined $bare ? $bare->control_in
                : ($ctx->control_head // $factory->make('Start')));
            $list_replaces = $bare;
        }

        # Helper: update scope when assigning to a variable.
        # Called with the variable name (string with sigil) and the resulting IR node.
        my $update_scope = sub ($var_name, $ir_node) {
            my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
            return unless defined $sa;
            my $scope = _ctx_scope($ctx);
            return unless defined $scope;
            my $new_scope = $scope->define($var_name, $ir_node);
            $sa->update_scope($new_scope);
        };

        my $op_val = $op->value();
        if ($op_val eq '=') {
            # FieldInfo target: set its default_value and return a new FieldInfo
            if ($target isa Chalk::IR::FieldInfo) {
                return Chalk::IR::FieldInfo->new(
                    name          => $target->name(),
                    attributes    => $target->attributes(),
                    default_value => $value,
                );
            }
            # VarDecl target: set its initializer and return it.
            # Preserve the original VarDecl's control input so the chain
            # stays anchored at the same point (this replaces the bare
            # VarDecl-without-init, not a new side-effect after it).
            if ($target isa Chalk::IR::Node::VarDecl) {
                # If value is an arrayref (from ParenExpr/ExpressionList),
                # wrap it in a HashRef node so it can be stored as a node input.
                # The emitter will render it as (k, v, ...) for hash variable init.
                # A parenthesized list (an arrayref of its items) is what the
                # declared variable makes of it: an array its elements
                # (ArrayLiteral), a hash its pairs (HashLiteral), a scalar
                # the comma operator's last value (the ExpressionList).
                my $init_value = $value;
                if (ref($value) eq 'ARRAY') {
                    my $sigil = substr($target->name()->value() // '$', 0, 1);
                    $init_value = $ctx->factory->make(
                        $sigil eq '@' ? 'ArrayLiteral' : $sigil eq '%' ? 'HashLiteral' : 'ExpressionList',
                        inputs       => [$value],
                    );
                }
                my $ctrl_in = $target->control_in;
                my $name_in = $target->name();
                # The refined node (with init) supersedes the bare one. It
                # gets a fresh per-position id; the bare node is unmerged
                # below so it falls out of the graph (its id is no longer
                # in the cache, so nodes() filters it out). Control is a
                # hash-excluded decoration copied via set_control_in.
                my $result = $ctx->factory->make('VarDecl',
                    scope        => $target->scope(),
                    inputs       => [$name_in, $init_value],
                );
                $result->set_control_in($ctrl_in) if defined $ctrl_in;

                # Update scope: rebind the variable to the refined VarDecl
                # and advance control so the next side-effect chains after it.
                # Replace the bare VarDecl in the graph with the refined one
                # (the bare version was merged by VariableDeclaration; the
                # refined version supersedes it).
                my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
                if (defined $sa
                        && $name_in isa Chalk::IR::Node::Constant
                        && defined $name_in->value()
                        && $name_in->value() =~ /^[\$\@\%]/) {
                    my $scope = _ctx_scope($ctx);
                    if (defined $scope) {
                        $sa->update_scope($scope->define($name_in->value(), $result));
                        $sa->update_control_head($result);
                    }
                    my $graph = $ctx->graph() // Chalk::IR::Graph->new;
                    $graph->unmerge($target);  # drop the bare VarDecl
                    $graph->merge($result);
                    $sa->update_graph($graph);
                }
                return $result;
            }
            # A list declaration's initializer: the right side, in list
            # context (`my ($a) = @in` is @in's first element).
            if ($target isa Chalk::IR::Node::ListAssign) {
                my $init = ref($value) eq 'ARRAY'
                    ? $ctx->factory->make('ExpressionList', inputs => [$value])
                    : $value;
                return undef unless defined $init;
                my $result = $ctx->factory->make('ListAssign',
                    scope  => $target->scope(),
                    inputs => [$target->names(), $init],
                );
                $result->set_control_in($target->control_in) if defined $target->control_in;
                # (a plain `($a, $b) = ...` had no bare node on the graph;
                # `(my $a) = ...` had its VarDecl)
                my $replaces = $list_replaces
                    // ($target->scope() eq '' ? undef : $target);
                $self->_publish_list_declaration($ctx, $result, $replaces);
                return $result;
            }
            # Plain variable assignment ($var = expr) — emit as BinaryExpr (Assign).
            # VarDecl is only for my/our/state declarations (handled above).
            my $assign_op_str = $op->value();
            my $assign_binop_type = $BINOP_MAP{$assign_op_str} // die "Unknown binary op: $assign_op_str";
            my $assign_result = $ctx->factory->make($assign_binop_type,
                inputs       => [$op, $target, $value],
                left         => $target,
                right        => $value,
            );
            # SSA: track reassignment in scope (new value per assignment)
            if ($target isa Chalk::IR::Node::Constant
                    && defined $target->value()
                    && $target->value() =~ /^[\$\@\%]/) {
                $update_scope->($target->value(), $assign_result);
            }
            return $assign_result;
        }

        die "GAP: a compound assignment ($op_val) to a list has no IR\n"
            if $target isa Chalk::IR::Node::ListAssign;
        # Compound assignment (.=, //=, +=, etc.)
        my $compound_result = $ctx->factory->make('CompoundAssign',
            op           => $op,
            inputs       => [$op, $target, $value],
        );
        if ($target isa Chalk::IR::Node::Constant
                && defined $target->value()
                && $target->value() =~ /^[\$\@\%]/) {
            $update_scope->($target->value(), $compound_result);
        }
        return $compound_result;
    }

    # §17 AssignOp — returns operator as Constant
    method AssignOp($ctx) {
        my $text = $ctx->scanned_text();
        $text =~ s/^\s+|\s+$//g;
        return _make_const($factory, $text);
    }

    # §4 PostfixModifier ::= /(?:if|unless|while|until|for|foreach)\b/ _ Expression
    # Returns CFG If or Loop node for control flow dispatch.
    method PostfixModifier($ctx) {
        my $text = $ctx->scanned_text();
        my $keyword;
        if ($text =~ /^\s*(if|unless|while|until|for(?:each)?)\b/) {
            $keyword = $1;
        }

        my @values = _collect_ir_values($ctx);
        my $condition;
        for my $val (@values) {
            if ($val isa Chalk::IR::Node) {
                $condition = $val;
                last;
            }
        }
        # (alt 1: a list, its first item apart)
        if ( ( my @items = grep { $_ isa Chalk::IR::Node } @values ) > 1 && $values[-1] isa Chalk::IR::Node::ExpressionList ) {
            $condition = $ctx->factory->make('ExpressionList', inputs => [ [ $items[0], $items[-1]->items()->@* ] ]);
        }

        return undef unless defined $keyword;

        # Build CFG nodes for loop-type modifiers (for/foreach/while/until)
        if ($keyword =~ /^(?:for|foreach|while|until)$/) {
            my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
            if (defined $sa) {
                my $scope   = _ctx_scope($ctx);
                my $control = $ctx->control_head // $factory->make('Start');
                if (defined $scope) {
                    my $loop_cond = $condition // $factory->make('Constant',
                        const_type => 'string', value => '__loop_bound__');
                    # For 'until', negate the condition (until X = while !X)
                    if ($keyword eq 'until') {
                        my $not_op = _make_const($factory, '!');
                        my $not_type = $UNOP_MAP{'!'} // die "Unknown unary op: !";
                        $loop_cond = $ctx->factory->make($not_type,
                            inputs       => [$not_op, $loop_cond],
                            operand      => $loop_cond,
                        );
                    }
                    my $loop = $factory->make('Loop',
                        entry_ctrl    => $control,
                        backedge_ctrl => undef,
                    );
                    my $if_node = $factory->make('If',
                        control   => $loop,
                        condition => $loop_cond,
                    );
                    my $body_proj = $factory->make('Proj', source => $if_node, index => 0);
                    my $exit_proj = $factory->make('Proj', source => $if_node, index => 1);
                    my $region = $factory->make('Region',
                        controls => [$exit_proj],
                    );
                    $loop->set_region($region);

                    # Merge the constructed CFG into the in-flight graph.
                    # Without these merges the Loop/If/Proj/Region would only
                    # be discovered via Graph::nodes() input-closure from
                    # Return; explicit merge makes them cache members and
                    # decouples reachability from traversal coincidence.
                    my $graph = $ctx->graph() // Chalk::IR::Graph->new;
                    $graph->merge($loop);
                    $graph->merge($if_node);
                    $graph->merge($body_proj);
                    $graph->merge($exit_proj);
                    $graph->merge($region);
                    $sa->update_graph($graph);

                    # Phase 1 mig 6: seed the Loop's schedule_data with
                    # empty body_stmts; ExpressionStatement will refine
                    # with the body expr.
                    $loop->set_schedule_data(
                        Chalk::Scheduler::EagerPinning::Loop->new(
                            node       => $loop,
                            body_stmts => [],
                        )
                    );

                    $sa->update_scope($scope);
                    $sa->update_control_head($region);
                    $sa->update_annotations({
                        loop       => $loop,
                        loop_if    => $if_node,
                        body_proj  => $body_proj,
                        exit_proj  => $exit_proj,
                        body_stmts => [],
                    });
                    return $loop;
                }
            }
        } elsif ($keyword =~ /^(?:if|unless)$/) {
            # Postfix if/unless: builds If/Proj/Region like IfStatement
            my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
            if (defined $sa) {
                my $scope   = _ctx_scope($ctx);
                my $control = $ctx->control_head // $factory->make('Start');
                if (defined $scope) {
                    # For 'unless', negate the condition (unless X = if !X)
                    my $cond = $condition;
                    if ($keyword eq 'unless') {
                        my $not_op2 = _make_const($factory, '!');
                        my $not_type2 = $UNOP_MAP{'!'} // die "Unknown unary op: !";
                        $cond = $ctx->factory->make($not_type2,
                            inputs       => [$not_op2, $condition],
                            operand      => $condition,
                        );
                    }
                    my $if_node = $factory->make('If',
                        control   => $control,
                        condition => $cond,
                    );
                    my $true_proj  = $factory->make('Proj', source => $if_node, index => 0);
                    my $false_proj = $factory->make('Proj', source => $if_node, index => 1);
                    my $region = $factory->make('Region',
                        controls => [$true_proj, $false_proj],
                    );
                    $if_node->set_region($region);

                    # Merge the constructed CFG into the in-flight graph.
                    # Without these merges the If/Proj/Region would only be
                    # discovered via Graph::nodes() input-closure from
                    # Return; explicit merge makes them cache members and
                    # decouples reachability from traversal coincidence.
                    my $graph = $ctx->graph() // Chalk::IR::Graph->new;
                    $graph->merge($if_node);
                    $graph->merge($true_proj);
                    $graph->merge($false_proj);
                    $graph->merge($region);
                    $sa->update_graph($graph);

                    # Phase 1 mig 5: mirror the empty-branch info onto
                    # the If node's schedule_data. ExpressionStatement
                    # will override this with the postfix body expr if
                    # the postfix-if has a (non-loop-jump) body.
                    $if_node->set_schedule_data(
                        Chalk::Scheduler::EagerPinning::If->new(
                            node       => $if_node,
                            then_stmts => [],
                            else_stmts => undef,
                        )
                    );

                    $sa->update_scope($scope);
                    $sa->update_control_head($region);
                    $sa->update_annotations({
                        then_stmts => [],
                        else_stmts => undef,
                        if_node    => $if_node,
                        true_proj  => $true_proj,
                        false_proj => $false_proj,
                    });
                    return $if_node;
                }
            }
        }

        return undef;
    }

    # §5 IfStatement ::= /(?:if|unless)\b/ _ ParenExpr _ Block
    #                   | /(?:if|unless)\b/ _ ParenExpr _ Block _ ElsifChain
    #                   | /(?:if|unless)\b/ _ ParenExpr _ Block _ /else\b/ _ Block
    method IfStatement($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $condition;
        my $then_body;
        my $else_body;
        my $keyword;

        # Extract keyword from scanned text
        my $text = $ctx->scanned_text();
        if ($text =~ /^\s*(if|unless)\b/) {
            $keyword = $1;
        }

        my $cond_leaf;
        my $then_leaf;
        my $else_leaf;
        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if (!defined $condition && $focus isa Chalk::IR::Node) {
                # First IR node is the condition (from ParenExpr)
                # Skip CFG If nodes from ElsifChain
                if ($focus isa Chalk::IR::Node::If) {
                    $else_body = [$focus];
                    next;
                }
                $condition = $focus;
                $cond_leaf = $leaf;  # remember condition leaf for pre-branch scope
            } elsif (defined $rule && $rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                if (defined $stmts) {
                    if (!defined $then_body) {
                        $then_body = $stmts;
                        $then_leaf = $leaf;
                    } else {
                        $else_body = $stmts;
                        $else_leaf = $leaf;
                    }
                }
            } elsif (ref($focus) eq 'ARRAY' && !defined $then_body) {
                $then_body = $focus;
                $then_leaf = $leaf;
            } elsif (ref($focus) eq 'ARRAY' && defined $then_body) {
                $else_body = $focus;
                $else_leaf = $leaf;
            } elsif ($focus isa Chalk::IR::Node::If) {
                # ElsifChain returns a CFG If node - wrap as else_body
                $else_body = [$focus];
            }
        }

        return undef unless defined $condition;

        $then_body //= [];

        # For 'unless', wrap condition in UnaryExpr with '!'
        if (defined $keyword && $keyword eq 'unless') {
            my $not_op3 = _make_const($factory, '!');
            my $not_type3 = $UNOP_MAP{'!'} // die "Unknown unary op: !";
            $condition = $ctx->factory->make($not_type3,
                inputs       => [$not_op3, $condition],
                operand      => $condition,
            );
        }

        # Build CFG nodes: If/Proj/Region for control flow
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            my $scope   = _ctx_scope($ctx);
            my $control = $ctx->control_head // $factory->make('Start');
            if (defined $scope) {
                my $if_node = $factory->make('If',
                    control   => $control,
                    condition => $condition,
                );
                my $true_proj  = $factory->make('Proj', source => $if_node, index => 0);
                my $false_proj = $factory->make('Proj', source => $if_node, index => 1);
                my $region = $factory->make('Region',
                    controls => [$true_proj, $false_proj],
                );

                # Extract per-branch final scopes from the leaf Contexts that
                # provided then_body and else_body. The scope field on those leaves
                # records the scope as it stood at the end of each branch.
                #
                # The pre-branch scope comes from the condition leaf's scope field,
                # not from scope directly: by the time the complete event runs, multiply()
                # has already merged the then-block's scope into the inherited state,
                # so scope may be contaminated with branch assignments.
                my $pre_scope;
                if (defined $cond_leaf) {
                    $pre_scope = _ctx_scope($cond_leaf);
                }
                $pre_scope //= $scope;

                my $then_scope  = $pre_scope;
                my $else_scope  = $pre_scope;
                if (defined $then_leaf) {
                    $then_scope = _ctx_scope($then_leaf) // $pre_scope;
                }
                if (defined $else_leaf) {
                    $else_scope = _ctx_scope($else_leaf) // $pre_scope;
                }

                # Merge branch scopes with eager Phi creation for variables
                # that differ between branches.
                my $pre_snapshot = $pre_scope->snapshot();
                my $merged_scope = $pre_scope->merge_with_phis(
                    $then_scope, $else_scope, $region, $factory,
                );

                # Merge CFG and Phi nodes into the in-flight graph so they
                # reach the method's graph via $graph->nodes(). Phis only
                # appear for divergent bindings; trivial Phis were already
                # collapsed inside merge_with_phis.
                my $graph = $ctx->graph() // Chalk::IR::Graph->new;
                $graph->merge($if_node);
                $graph->merge($true_proj);
                $graph->merge($false_proj);
                $graph->merge($region);

                # Tell the If node its post-construct merge point so the
                # Block control-chain fixup pass can advance past it.
                $if_node->set_region($region);
                my $diff = $merged_scope->diff($pre_snapshot);
                for my $var_name (keys $diff->%*) {
                    my $node = $diff->{$var_name};
                    next unless defined $node && blessed($node);
                    next unless $node isa Chalk::IR::Node::Phi;
                    $graph->merge($node);
                }
                $sa->update_graph($graph);

                # Phase 1 mig 5: populate the If's schedule_data with
                # the then/else statement lists so the scheduler can
                # find them without consulting Context annotations.
                $if_node->set_schedule_data(
                    Chalk::Scheduler::EagerPinning::If->new(
                        node       => $if_node,
                        then_stmts => $then_body,
                        else_stmts => $else_body,
                    )
                );

                $sa->update_scope($merged_scope);
                $sa->update_control_head($region);
                $sa->update_annotations({
                    then_stmts => $then_body,
                    else_stmts => $else_body,
                    if_node    => $if_node,
                    true_proj  => $true_proj,
                    false_proj => $false_proj,
                });
                return $if_node;
            }
        }

        return undef;
    }

    # §5 ElsifChain ::= /elsif\b/ _ ParenExpr _ Block
    #                  | /elsif\b/ _ ParenExpr _ Block _ ElsifChain
    #                  | /elsif\b/ _ ParenExpr _ Block _ /else\b/ _ Block
    # Returns a CFG If node (elsif is just a nested if)
    method ElsifChain($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $condition;
        my $then_body;
        my $else_body;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule();

            if (!defined $condition && $focus isa Chalk::IR::Node) {
                # Skip CFG If nodes from nested ElsifChain
                if ($focus isa Chalk::IR::Node::If) {
                    $else_body = [$focus];
                    next;
                }
                $condition = $focus;
            } elsif (defined $rule && $rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                if (defined $stmts) {
                    if (!defined $then_body) {
                        $then_body = $stmts;
                    } else {
                        $else_body = $stmts;
                    }
                }
            } elsif (ref($focus) eq 'ARRAY' && !defined $then_body) {
                $then_body = $focus;
            } elsif (ref($focus) eq 'ARRAY' && defined $then_body) {
                $else_body = $focus;
            } elsif ($focus isa Chalk::IR::Node::If) {
                # Nested ElsifChain returns a CFG If node
                $else_body = [$focus];
            }
        }

        return undef unless defined $condition;

        $then_body //= [];

        # Build CFG nodes for the elsif branch
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            my $scope   = _ctx_scope($ctx);
            my $control = $ctx->control_head // $factory->make('Start');
            if (defined $scope) {
                my $if_node = $factory->make('If',
                    control   => $control,
                    condition => $condition,
                );
                my $true_proj  = $factory->make('Proj', source => $if_node, index => 0);
                my $false_proj = $factory->make('Proj', source => $if_node, index => 1);
                my $region = $factory->make('Region',
                    controls => [$true_proj, $false_proj],
                );
                $if_node->set_region($region);

                # Phase 1 mig 5: same as IfStatement — record branch
                # bodies on the If's schedule_data.
                $if_node->set_schedule_data(
                    Chalk::Scheduler::EagerPinning::If->new(
                        node       => $if_node,
                        then_stmts => $then_body,
                        else_stmts => $else_body,
                    )
                );

                $sa->update_scope($scope);
                # Suppress the elsif's internal Region from leaking outward.
                # ElsifChain is parsed as a sub-rule of IfStatement; publishing
                # the Region here would make the enclosing IfStatement read it
                # as the OUTER If's control predecessor (via _mul_ctx) instead
                # of the statement before the if. Publishing Start makes
                # _mul_ctx prefer the enclosing item's accumulated predecessor
                # (left non-Start wins over right Start), the same suppression
                # Block's action uses. The outer If's successor still chains
                # off IfStatement's own published Region; the elsif's branch
                # bodies are carried on the If node's schedule_data, not here.
                $sa->update_control_head($factory->make('Start'));
                $sa->update_annotations({
                    then_stmts => $then_body,
                    else_stmts => $else_body,
                    if_node    => $if_node,
                    true_proj  => $true_proj,
                    false_proj => $false_proj,
                });
                return $if_node;
            }
        }

        return undef;
    }

    # §6 WhileStatement ::= /(?:while|until)\b/ _ ParenExpr _ Block
    # Returns CFG Loop node for control flow dispatch
    method WhileStatement($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $keyword;
        my $condition;
        my $body;
        my $cond_leaf;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule() // '';

            # The keyword is a plain string leaf (from regex scan), not a Constant node
            if (!defined $keyword && defined $focus && !ref($focus)
                    && $focus =~ /^(?:while|until)$/) {
                $keyword = $focus;
            } elsif (defined $keyword && !defined $condition) {
                # First IR node after keyword is the condition (from ParenExpr/Expression)
                if ($focus isa Chalk::IR::Node) {
                    $condition = $focus;
                    $cond_leaf = $leaf;
                } elsif (ref($focus) eq 'ARRAY' && $focus->@*) {
                    # ParenExpr may produce an array; take first element as condition
                    $condition = $focus->[0];
                    $cond_leaf = $leaf;
                }
            } elsif (defined $condition && !defined $body
                    && defined $rule && $rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                $body = $stmts if defined $stmts;
            } elsif (defined $condition && !defined $body && ref($focus) eq 'ARRAY') {
                # Block body
                $body = $focus;
            }
        }

        return undef unless defined $keyword && defined $condition;

        $body //= [];

        # Build CFG nodes: Loop/If/Proj/Region for control flow
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            my $scope   = _ctx_scope($ctx);
            my $control = $ctx->control_head // $factory->make('Start');
            if (defined $scope) {
                # Pre-loop scope: read from the condition leaf, not from
                # $ctx directly. By the time WhileStatement's complete event
                # runs, multiply() has already merged the body's scope into
                # $ctx, contaminating the pre-loop view. The condition leaf
                # captured scope before the body was multiplied in. Same
                # workaround as IfStatement uses.
                my $pre_loop_scope = $scope;
                if (defined $cond_leaf) {
                    my $cond_scope = _ctx_scope($cond_leaf);
                    $pre_loop_scope = $cond_scope if defined $cond_scope;
                }

                my $loop = $factory->make('Loop',
                    entry_ctrl    => $control,
                    backedge_ctrl => undef,
                );
                my $if_node = $factory->make('If',
                    control   => $loop,
                    condition => $condition,
                );
                my $body_proj = $factory->make('Proj', source => $if_node, index => 0);
                my $exit_proj = $factory->make('Proj', source => $if_node, index => 1);

                # Collect post-body scope bindings for Phi backedge wiring.
                my %body_final_bindings;
                for my $leaf (_collect_ir_leaves($ctx)) {
                    my $leaf_scope = _ctx_scope($leaf);
                    if (defined $leaf_scope) {
                        for my $name ($leaf_scope->variable_names()) {
                            my $binding = $leaf_scope->lookup($name);
                            $body_final_bindings{$name} = $binding if defined $binding;
                        }
                    }
                }

                # Create Phi nodes for loop-carried variables directly here.
                # While loops have no iterator variable, so pass undef.
                my $pre_snapshot = $pre_loop_scope->snapshot();
                my $post_loop_scope = $pre_loop_scope->merge_for_loop(
                    \%body_final_bindings, $loop, $factory, undef,
                );

                my $region = $factory->make('Region',
                    controls => [$exit_proj],
                );
                $loop->set_region($region);

                # Merge CFG and Phi nodes into the in-flight graph so they
                # reach the method graph via $graph->nodes().
                my $graph = $ctx->graph() // Chalk::IR::Graph->new;
                $graph->merge($loop);
                $graph->merge($if_node);
                $graph->merge($body_proj);
                $graph->merge($exit_proj);
                $graph->merge($region);
                my $diff = $post_loop_scope->diff($pre_snapshot);
                for my $var_name (keys $diff->%*) {
                    my $node = $diff->{$var_name};
                    next unless defined $node && blessed($node);
                    next unless $node isa Chalk::IR::Node::Phi;
                    $graph->merge($node);
                }
                $sa->update_graph($graph);

                # Phase 1 mig 6: record the body statements on the
                # Loop's schedule_data so the scheduler can find them
                # without consulting Context annotations.
                $loop->set_schedule_data(
                    Chalk::Scheduler::EagerPinning::Loop->new(
                        node       => $loop,
                        body_stmts => $body,
                    )
                );

                $sa->update_scope($post_loop_scope);
                $sa->update_control_head($region);
                $sa->update_annotations({
                    body_stmts => $body,
                    loop       => $loop,
                    loop_if    => $if_node,
                    body_proj  => $body_proj,
                    exit_proj  => $exit_proj,
                });
                return $loop;
            }
        }

        return undef;
    }

    # §6 ForStatement — not needed for Tier C (C-style for loops)
    # §6 ForStatement ::= /for\b/ _ /\(/ _ Expression? _ /;/ _ Expression? _ /;/
    #                     _ Expression? _ /\)/ _ Block
    #
    # C-style for loop. The three Expression slots are init, cond, and
    # incr in source order. We build the same CFG shape as
    # WhileStatement: Loop / If / Proj / Region (plus loop-carried Phis
    # for variables changed in the body), with incr appended to the
    # body so it runs each iteration. Init is left as a body item
    # preceding the Loop in source order — the Block fixup pass
    # threads it onto the control chain just like any other
    # statement-position side effect.
    method ForStatement($ctx) {
        my @leaves = _collect_ir_leaves($ctx);

        # The grammar slot order is: init, cond, incr. The first IR
        # leaf is init (a VarDecl typically, or any Expression), the
        # next is cond, the next is incr.
        my ($init, $cond, $incr, $body, $cond_leaf, $body_leaf);
        my $slot = 0;  # 0=init, 1=cond, 2=incr, 3=body
        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule  = $leaf->rule() // '';

            if ($rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                $body = $stmts if defined $stmts;
                $body_leaf = $leaf;
                next;
            }

            # Skip non-IR leaves (punctuation, whitespace, scalars).
            next unless ref($focus) || ($focus isa Chalk::IR::Node);
            next unless ($focus isa Chalk::IR::Node) || ref($focus) eq 'ARRAY';

            if ($slot == 0) {
                $init = $focus;
                $slot = 1;
            } elsif ($slot == 1) {
                $cond = $focus;
                $cond_leaf = $leaf;
                $slot = 2;
            } elsif ($slot == 2) {
                $incr = $focus;
                $slot = 3;
            }
        }

        $body //= [];

        # cond is required for a meaningful loop; if missing, treat as
        # while (1) — synthesize a Constant true.
        if (!defined $cond) {
            $cond = $factory->make('Constant',
                const_type => 'bool', value => 'true');
        }

        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        return undef unless defined $sa;

        my $scope   = _ctx_scope($ctx);
        return undef unless defined $scope;
        my $control = $ctx->control_head // $factory->make('Start');

        # Pre-loop scope from the condition leaf (matches WhileStatement
        # pattern: by the time ForStatement's complete event fires,
        # multiply() has merged the body's scope into $ctx).
        my $pre_loop_scope = $scope;
        if (defined $cond_leaf) {
            my $cs = _ctx_scope($cond_leaf);
            $pre_loop_scope = $cs if defined $cs;
        }

        my $loop = $factory->make('Loop',
            entry_ctrl    => $control,
            backedge_ctrl => undef,
        );
        my $if_node = $factory->make('If',
            control   => $loop,
            condition => $cond,
        );
        my $body_proj = $factory->make('Proj', source => $if_node, index => 0);
        my $exit_proj = $factory->make('Proj', source => $if_node, index => 1);

        # Append incr to body so it runs each iteration (before backedge).
        my @effective_body = $body->@*;
        push @effective_body, $incr if defined $incr;

        # Collect post-body scope bindings for Phi backedge wiring.
        my %body_final_bindings;
        for my $leaf (_collect_ir_leaves($ctx)) {
            my $leaf_scope = _ctx_scope($leaf);
            if (defined $leaf_scope) {
                for my $name ($leaf_scope->variable_names()) {
                    my $binding = $leaf_scope->lookup($name);
                    $body_final_bindings{$name} = $binding if defined $binding;
                }
            }
        }

        # Create Phi nodes for loop-carried variables.
        my $pre_snapshot = $pre_loop_scope->snapshot();
        my $post_loop_scope = $pre_loop_scope->merge_for_loop(
            \%body_final_bindings, $loop, $factory, undef,
        );

        my $region = $factory->make('Region',
            controls => [$exit_proj],
        );
        $loop->set_region($region);

        # Merge CFG and Phi nodes into the in-flight graph.
        my $graph = $ctx->graph() // Chalk::IR::Graph->new;
        $graph->merge($loop);
        $graph->merge($if_node);
        $graph->merge($body_proj);
        $graph->merge($exit_proj);
        $graph->merge($region);
        my $diff = $post_loop_scope->diff($pre_snapshot);
        for my $var_name (keys $diff->%*) {
            my $node = $diff->{$var_name};
            next unless defined $node && blessed($node);
            next unless $node isa Chalk::IR::Node::Phi;
            $graph->merge($node);
        }
        $sa->update_graph($graph);

        # Phase 1 migration 3+6: tag the Loop with C-style for-shape
        # recognition + body statements via schedule_data. The
        # is_for_style flag tells the scheduler to emit
        # `for (init; cond; step)` instead of
        # `{ init; while (cond) { ...; step } }`.
        $loop->set_schedule_data(
            Chalk::Scheduler::EagerPinning::Loop->new(
                node         => $loop,
                is_for_style => true,
                for_init     => $init,
                for_step     => $incr,
                body_stmts   => \@effective_body,
            )
        );

        $sa->update_scope($post_loop_scope);
        $sa->update_control_head($region);
        $sa->update_annotations({
            body_stmts => \@effective_body,
            loop       => $loop,
            loop_if    => $if_node,
            body_proj  => $body_proj,
            exit_proj  => $exit_proj,
        });

        # During-parse control threading for the hoisted init node:
        # When the init carries control (a VarDecl `my $i = 0` or a bare-assign
        # Assign `$i = 0`), its action fires inside the for-paren and calls
        # update_control_head($init), clobbering the predecessor that arrived
        # via the StatementItem lateral-seed channel. Walk the Context multiply
        # tree to find the predecessor that was active BEFORE the init's
        # update_control_head fired, then re-thread init.control_in to that
        # predecessor. This mirrors the Block control-chain rebuild's effect on
        # hoisted init nodes, making the during-parse chain identical to the
        # rebuild's so the rebuild can eventually be deleted. Covers any
        # control-carrying init node, not just VarDecl.
        if (defined $init && blessed($init) && $init->can('set_control_in')) {
            # A VarDecl init publishes ITSELF as control_head while parsing the
            # for-paren, clobbering the predecessor — recover it by walking the
            # multiply tree for the node that sat before the init. A bare-assign
            # init (`$i = 0`, an Assign) does NOT publish, so the predecessor is
            # still intact in $ctx->control_head; the tree-walk returns undef
            # and we fall back to it. Either way the init's control_in becomes
            # the statement preceding the loop, matching the Block rebuild.
            my $pre_init_ch = _find_pre_init_control_head($ctx, $init)
                // $ctx->control_head;
            if (defined $pre_init_ch) {
                $init->set_control_in($pre_init_ch);
                # The Loop is hoisted right after the init ([init, loop]) and
                # must chain off the init. A VarDecl init publishes itself as
                # control_head during the for-paren parse, so the Loop already
                # sees it; a non-publishing init (bare-assign Assign) does not,
                # leaving the Loop chained to the pre-init predecessor. Rewire
                # the Loop's control input to the init so the hoisted pair forms
                # a contiguous chain (pre_init -> init -> loop), matching the
                # Block rebuild. Only when they currently disagree.
                if (refaddr($loop->control_in // 0) != refaddr($init)) {
                    $loop->set_control_in($init);
                }
            }
        }

        # Return value: for the Block fixup pass to thread the init
        # onto the control chain BEFORE the Loop, we return an arrayref
        # [init, loop]. StatementList already flattens arrayrefs into
        # the statement list. If there's no init, return just the loop.
        if (defined $init) {
            return [$init, $loop];
        }
        return $loop;
    }

    # §6 ForeachStatement ::= /for(?:each)?\b/ _ IteratorVariable _ ParenExpr _ Block
    # Returns CFG Loop node for control flow dispatch
    method ForeachStatement($ctx) {
        my @leaves = _collect_ir_leaves($ctx);
        my $iterator;
        my $list;
        my $body;
        my $list_leaf;

        for my $leaf (@leaves) {
            my $focus = $leaf->extract();
            my $rule = $leaf->rule() // '';

            if ($focus isa Chalk::IR::Node::Constant
                    && defined $focus->value()
                    && $focus->value() =~ /^[\$\@\%]/
                    && !defined $iterator) {
                $iterator = $focus;
            } elsif ($rule eq 'Block') {
                my $stmts = _block_stmts($focus);
                $body //= $stmts if defined $stmts;
            } elsif (ref($focus) eq 'ARRAY' && defined $iterator && !defined $list) {
                # First array after iterator is the list (from ParenExpr)
                $list = $focus;
                $list_leaf = $leaf;
            } elsif (ref($focus) eq 'ARRAY' && defined $list) {
                # Second array is the body (from Block)
                $body //= $focus;
            } elsif ($focus isa Chalk::IR::Node && !defined $list
                    && defined $iterator) {
                $list = $focus;
                $list_leaf = $leaf;
            }
        }

        return undef unless defined $iterator;

        $body //= [];

        # Build CFG nodes: Loop/If/Proj/Region for control flow
        my $sa = Chalk::Bootstrap::Semiring::SemanticAction->current_instance();
        if (defined $sa) {
            my $scope   = _ctx_scope($ctx);
            my $control = $ctx->control_head // $factory->make('Start');
            if (defined $scope) {
                # Pre-loop scope: read from the list-leaf, not from $ctx
                # directly. By the time ForeachStatement's complete event
                # runs, multiply() has already merged the body's scope into
                # $ctx, contaminating the pre-loop view. The list leaf
                # captured scope before the body was multiplied in.
                my $pre_loop_scope = $scope;
                if (defined $list_leaf) {
                    my $ls = _ctx_scope($list_leaf);
                    $pre_loop_scope = $ls if defined $ls;
                }

                my $loop_cond = $factory->make('Constant',
                    const_type => 'string', value => '__loop_bound__');
                my $loop = $factory->make('Loop',
                    entry_ctrl    => $control,
                    backedge_ctrl => undef,
                );
                my $if_node = $factory->make('If',
                    control   => $loop,
                    condition => $loop_cond,
                );
                my $body_proj = $factory->make('Proj', source => $if_node, index => 0);
                my $exit_proj = $factory->make('Proj', source => $if_node, index => 1);

                # Collect post-body scope bindings for Phi backedge wiring.
                # If a variable was assigned inside the loop body (e.g., $sum = $sum + $x),
                # the body leaf scope field will have a scope binding that differs from the
                # pre-loop value. These become the backedge values in the Phi nodes.
                my %body_final_bindings;
                for my $leaf (_collect_ir_leaves($ctx)) {
                    my $leaf_scope = _ctx_scope($leaf);
                    if (defined $leaf_scope) {
                        for my $name ($leaf_scope->variable_names()) {
                            my $binding = $leaf_scope->lookup($name);
                            $body_final_bindings{$name} = $binding if defined $binding;
                        }
                    }
                }

                # Create Phi nodes for loop-carried variables directly here.
                # The iterator variable is defined by the loop itself and excluded.
                my $iterator_name = defined $iterator ? $iterator->value() : undef;
                my $pre_snapshot = $pre_loop_scope->snapshot();
                my $post_loop_scope = $pre_loop_scope->merge_for_loop(
                    \%body_final_bindings, $loop, $factory, $iterator_name,
                );

                my $region = $factory->make('Region',
                    controls => [$exit_proj],
                );
                $loop->set_region($region);

                # Merge CFG and Phi nodes into the in-flight graph.
                my $graph = $ctx->graph() // Chalk::IR::Graph->new;
                $graph->merge($loop);
                $graph->merge($if_node);
                $graph->merge($body_proj);
                $graph->merge($exit_proj);
                $graph->merge($region);
                my $diff = $post_loop_scope->diff($pre_snapshot);
                for my $var_name (keys $diff->%*) {
                    my $node = $diff->{$var_name};
                    next unless defined $node && blessed($node);
                    next unless $node isa Chalk::IR::Node::Phi;
                    $graph->merge($node);
                }
                $sa->update_graph($graph);

                # EagerPinning-dialect ScheduleMeta on the Loop node. Phase 1
                # migrations 1+6: iterator/list and body_stmts are scheduler
                # interpretations of the IR; they live on the Loop's
                # schedule_data, not on structural fields. The Context
                # annotations below are kept alive until Phase 5 cutover so
                # the existing cfg_state-driven codegen still works.
                $loop->set_schedule_data(
                    Chalk::Scheduler::EagerPinning::Loop->new(
                        node       => $loop,
                        iterator   => $iterator,
                        list       => $list,
                        body_stmts => $body,
                    )
                );

                $sa->update_scope($post_loop_scope);
                $sa->update_control_head($region);
                $sa->update_annotations({
                    body_stmts => $body,
                    loop       => $loop,
                    loop_if    => $if_node,
                    body_proj  => $body_proj,
                    exit_proj  => $exit_proj,
                    iterator   => $iterator,
                    list       => $list,
                });
                return $loop;
            }
        }

        return undef;
    }

    # §6 IteratorVariable ::= /my\b/ WS ScalarVariable | ScalarVariable
    # Returns variable name as Constant
    method IteratorVariable($ctx) {
        my $text = $ctx->scanned_text();
        if ($text =~ /(\$\w+)/) {
            return _make_var_const($factory, $1);
        }
        return undef;
    }

    # §8 VariableList ::= Variable | VariableList _ /,/ _ Variable
    # The declared names, in order: an arrayref of variable Constants. A
    # name the scope already binds resolves to its binding (a VarDecl or a
    # ListAssign); the declaration is of the name, so it is read back.
    method VariableList($ctx) {
        my @names;
        for my $val (_collect_ir_values($ctx)) {
            for my $v (ref($val) eq 'ARRAY' ? $val->@* : $val) {
                # `undef` holds a place in the list: the keyword's Constant
                if ((!ref $v && defined $v && $v =~ /\A\s*undef\s*\z/)
                        || ($v isa Chalk::IR::Node::Constant && ($v->const_type() // '') =~ /\A(?:undef|string)\z/
                            && ($v->value() // '') eq 'undef')) {
                    push @names, _make_keyword_const($factory, 'undef');
                    next;
                }
                next unless ref $v;    # a terminal's text (the comma)
                my $name = _declared_name_const($factory, $v);
                die "GAP: a declaration list holding something other than a variable has no IR\n"
                    unless defined $name;
                push @names, $name;
            }
        }
        return \@names;
    }

}

1;
