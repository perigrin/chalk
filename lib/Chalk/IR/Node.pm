# ABOUTME: Base class for all IR nodes in the Chalk Sea of Nodes representation.
# ABOUTME: Provides id, use-def chains, content_hash, stamp, and compat_class fields.
use 5.42.0;
use utf8;
use experimental 'class';
use Chalk::MOP::Type;

class Chalk::IR::Node {

    # HOW OFTEN ANY EDGE HAS MOVED, of any node: what a graph's list of its
    # nodes is good for (Chalk::IR::Graph's nodes). A consumer added or taken
    # away counts itself.
    my $edges = 0;
    sub edge_version ($class) { return $edges }

    # Stable content-based ID for the node
    field $id :param :reader;

    # Producer nodes - nodes that produce values consumed by this node
    field $inputs :param :reader = [];

    # Consumer nodes - nodes that consume values produced by this node
    # This is mutable to allow building the graph
    field $consumers :reader = [];

    # The node's type, a Chalk::MOP::Type, or undef before it has one. Not in
    # content_hash: a type found later does not make another node.
    field $stamp :reader = undef;

    # Optional compat_class overrides the result of class() for back-compat
    field $compat_class :param :reader = undef;

    # Effect-chain predecessor when this node appears as a statement-position
    # side effect (bare Call, bare Assign, etc.). Set by the Block control-
    # chain fixup pass via set_control_in(); undef for nodes in pure-data
    # position. Not part of content_hash: side-effect vs pure-data uses of
    # the same content (e.g. `foo()` as statement vs as expression) should
    # still hash-cons to the same node; control_in is a per-use decoration.
    field $control_in :reader = undef;

    # THE MEMORY VERSION THIS NODE READS OR FOLLOWS (wire v2's `mem_in`,
    # docs/plans/2026-11-20-wire-v2.md section 3): a read's memory, a store's
    # or a call's version before it, a Return's memory at the end. A consumer
    # edge like control_in -- the version lists this node among its consumers
    # -- but, unlike control_in, part of content_hash: two reads of one place
    # at two versions are two values. Never an input: `inputs` holds values.
    field $mem_in :param :reader = undef;

    # THIS NODE IS A MEMORY VERSION (wire v2's `mem_out`): a store, a call, a
    # read placed as one. MemStart and a memory Phi are versions by their op.
    field $mem_out :param :reader = 0;

    # Per-node scheduler interpretation, populated lazily by the scheduler
    # via set_schedule_data(). Holds a Chalk::Scheduler::ScheduleMeta
    # subclass instance whose dialect (EagerPinning, GCM, ...) matches the
    # scheduler that produced the current Schedule. Excluded from
    # content_hash for the same reason as control_in: it is a per-use
    # decoration, not a structural property of the node's content.
    field $schedule_data :reader = undef;

    # T1's integer interval for this value, [lo, hi], as Chalk::IR::Analysis::Ranges's
    # integer_intervals proved it; undef where nothing is proven. Cached on the
    # node, like Simple's _idepth, so it lives and dies with the node: no table
    # beside the graph, and nothing chalk cannot compile when it compiles
    # itself (CLAUDE.md constraint 5). Excluded from content_hash: a fact about
    # the value, not part of its content.
    field $int_interval :reader = undef;

    # What the target's shape pass settled about this value (T2's
    # Builder::Shape: whether it is a list, its LLVM type). No part of T1.
    field %shape;
    method shape($what) { return $shape{$what} }
    method set_shape( $what, $is ) { $shape{$what} = $is; return }

    # On a Return: its program's nodes have had integer_intervals run over them.
    field $intervals_analysed :reader = false;

    # Add a consumer to this node's consumer list
    method add_consumer($node) {
        $edges++;
        push $consumers->@*, $node;
    }

    # Remove a consumer from this node's consumer list -- that node, not
    # every node of its id: content-hashed ids collide (a Coerce Analysis
    # replaces with one of the same content), and removing the old one by id
    # dropped the new one too.
    method remove_consumer($node) {
        $edges++;
        my $target = refaddr($node);
        $consumers->@* = grep { refaddr($_) != $target } $consumers->@*;
    }

    # Abstract method - subclasses must implement
    method operation() {
        die ref($self) . " must implement operation()";
    }

    # Is this node FIXED — does it have an effect that pins it to a point in the
    # control chain, rather than being a pure value free to float?
    #
    # A PROPERTY OF THE TYPE, deliberately. The same question is answered today
    # by %STATEMENT_EFFECT_OPS, a list of op NAMES held beside the classes,
    # consulted by string comparison (96 such comparisons over 19 ops across
    # lib/). That registry is already incomplete: `Unwind` — a `die`, which
    # ABORTS — is absent from it, and the backend compensates with hand-written
    # `eq 'Unwind'` special cases.
    #
    # The prior-art survey (docs/research/2026-08-13-branch-merge-prior-art.md)
    # found that production Sea-of-Nodes compilers make this a type property.
    # In Graal an effectful node IS a FixedNode, which is why its
    # diamond-collapse test degenerates to "is the arm empty?" — the
    # side-effect question is subsumed structurally and never asked. Chalk
    # cannot take that shortcut while the answer lives in a name list a
    # consumer must remember to consult.
    #
    # Default FALSE: a node is pure unless its class says otherwise. That is the
    # safe default for the registry's PURPOSE (control-chain threading, which
    # only ever needs to include more) but NOT for a collapse pass, which needs
    # the answer to be complete — which is why the accompanying test pins every
    # registry entry against this method rather than trusting either alone.
    method is_fixed() { return false }

    # May a cached SSA ref for this node go STALE across a store?
    #
    # A PROPERTY OF THE TYPE, for the same reason is_fixed is. The same
    # question was answered by %MUTABLE_READ_OPS and %PURE_DESCEND_OPS in the
    # retired fallback backend — two op-name lists whose `if/elsif` leaves a
    # THIRD bucket implicit, so an op in neither list answers "no" by falling
    # off the end.
    #
    #   mutable_read — reads a mutable location (a pad slot, an aggregate
    #                  element, an object field, a stash entry). Its lowered
    #                  value is program-point-dependent: a later store changes
    #                  what an identical load returns. Answer YES, stop.
    #   transparent  — my value is stale exactly when an input's is, so the
    #                  answer comes from my inputs. Descend.
    #   opaque       — a fixed SSA value at a single program point. Either an
    #                  effect that executes once at its control position, or a
    #                  value with no mutable provenance. Answer NO, stop.
    #
    # NOTE the middle bucket is TRANSPARENCY, not purity. Coerce, Interpolate
    # and TernaryExpr are all in it and none is pure in any ordinary sense.
    # What they share is that staleness passes THROUGH them.
    #
    # DEFAULT mutable_read, and the direction is the whole point. Under the
    # registry pair the implicit default was "opaque" — a new op silently
    # answered "no, this cannot go stale", and a wrong NO serves a stale SSA
    # ref across a store (the whole-branch review C1/C2 miscompile class). A
    # wrong `mutable_read` only re-lowers a node that did not need it. The
    # unsafe direction must cost performance, not correctness.
    #
    # is_fixed defaults FALSE for the opposite reason and that is not an
    # inconsistency: its registry's purpose only ever needs to include more,
    # while this one's needs to be complete.
    method staleness_kind() { return 'mutable_read' }

    # Does each occurrence of this op get its OWN node, or do textually
    # identical occurrences share one?
    #
    #   per_call    — every make() allocates a fresh node with a counter id.
    #                 A distinct side effect, allocation, or control position:
    #                 two identical Prints at different program points are two
    #                 effects, and hash-consing them drops one (019eb6ff #1).
    #   hash_consed — identical content IS the identical node. A pure value.
    #
    # A PROPERTY OF THE TYPE, like is_fixed and staleness_kind. make() answers
    # it today in five structurally identical branches, from four tables
    # (%ROUTED_CFG, %STATEMENT_EFFECT_OPS, %ALLOC_OPS, and membership in
    # %DATA_CLASSES) plus three ops hardcoded ahead of all of them (Phi,
    # VarDecl, ListAssign). Measured: 62 hash_consed, 19 per_call.
    #
    # DEFAULT per_call — the conservative direction, on the same principle as
    # staleness_kind. A class that declares nothing gets its own node per
    # occurrence: that costs a missed dedup. The opposite default would share
    # one node between two occurrences of an op nobody classified, which
    # silently drops the second effect. Losing an optimisation beats losing a
    # statement.
    #
    # LIMIT, measured and deliberate: for Start/Return/Unwind identity depends
    # on the ENTRY POINT, not on the type — make() hash-conses them while
    # make_cfg() allocates fresh (NodeFactory.pm:110-115 documents this as
    # intent). This describes make(). make_cfg() is a separate constructor
    # whose contract is "always fresh" for every op it accepts, and a node
    # built through it is per-call whatever its type says. That exception is
    # pinned by t/bootstrap/ir/node-identity-kind.t so a later unification has
    # to preserve it or change it on purpose.
    #
    # A `sub`, NOT a `method`, and that is load-bearing: make() must know the
    # answer BEFORE it constructs anything, because a node's id is fixed at
    # new() and there is no set_id. A `method` cannot be called on a class name
    # ("Cannot invoke method ... on a non-instance") and a feature-class
    # instance cannot be faked to stand in for one ("Attempt to bless into a
    # class"), so an instance method could not be consulted at the point that
    # needs it. A plain sub in a class block is a class method, inherits
    # through :isa like any other, and is findable via can().
    sub identity_kind ($) { return 'per_call' }

    method class() {
        return $compat_class if defined $compat_class;
        return $self->operation();
    }

    # Serialize inputs to a list of ID strings for content_hash.
    # Handles undef, nested arrayrefs, and plain node inputs.
    method _serialize_inputs() {
        my @parts;
        for my $input ($self->inputs()->@*) {
            if (!defined $input) {
                push @parts, 'undef';
            } elsif (ref($input) eq 'ARRAY') {
                my @ids = map { defined($_) ? $_->id() : 'undef' } $input->@*;
                push @parts, '[' . join(',', @ids) . ']';
            } else {
                push @parts, $input->id();
            }
        }
        push @parts, 'mem=' . $mem_in->id() if blessed($mem_in);
        # (a place is not a read of the same variable: two nodes)
        push @parts, 'place' . ( $self->vivify ? '+vivify' : '' ) if ( $self isa Chalk::IR::Node::Access || $self isa Chalk::IR::Node::CellRead ) && $self->place;
        return @parts;
    }

    method content_hash() {
        return join('|', $self->operation(), $self->_serialize_inputs());
    }

    # Late-binding setter for the per-node scheduler interpretation.
    # Called by the scheduler as it walks the graph and decides what
    # surface syntax each control-affecting node should emit.
    method set_schedule_data($meta) {
        $schedule_data = $meta;
        return;
    }

    # Set by Chalk::IR::Analysis::Ranges::integer_intervals only.
    method set_int_interval($iv) {
        $int_interval = $iv;
        return;
    }

    method mark_intervals_analysed() {
        $intervals_analysed = true;
        return;
    }

    # set_stamp($type) -> the node's type, or undef to take it away.
    method set_stamp($new_stamp) {
        die "a stamp is a Chalk::MOP::Type, not '$new_stamp'\n" if defined $new_stamp && !( $new_stamp isa Chalk::MOP::Type );
        $stamp = $new_stamp;
        return;
    }

    # stamp_is(@names) -> is the node's type the one of any of these names? A
    # node with no type is none of them.
    method stamp_is (@names) { return $stamp ? $stamp->is(@names) : false }

    # stamp_name -> the type's name, a class's object an Object; '' with no type.
    method stamp_name () { return $stamp ? $stamp->plain->name : '' }

    # is_untyped -> no type yet, or Unknown.
    method is_untyped () { return $stamp ? $stamp->is('Unknown') : true }

    # Late-binding setter for the effect-chain predecessor.
    # Maintains the bidirectional use-def edge by adjusting consumer
    # registration on the old and new predecessors. Called by the
    # Block control-chain fixup pass in Perl::Actions when this node
    # appears as a statement-position side effect.
    # Late-binding setter for the memory edge, keeping the version's consumer
    # list as set_control_in keeps a control predecessor's. (The content hash
    # was the node's when it was made: a hash-consed node is given its
    # mem_in at construction, `mem_in => $version`.)
    method set_mem_in($m) {
        my $old = $mem_in;
        $mem_in = $m;
        $self->_let_go($old);
        $m->add_consumer($self) if blessed($m);
        return;
    }

    method set_mem_out($v) {
        $mem_out = $v ? 1 : 0;
        return;
    }

    method set_control_in($ctrl) {
        my $old = $control_in;
        $control_in = $ctrl;
        $self->_let_go($old);
        if (defined $ctrl) {
            $ctrl->add_consumer($self);
        }
        return;
    }

    # rewire_input($i, $to): its input $i is $to from now on. (Its id stays the one it was made with.)
    method rewire_input ( $i, $to ) {
        my $old = $inputs->[$i];
        $inputs->[$i] = $to;
        $to->add_consumer($self);
        $self->_let_go($old);
        return;
    }

    # _let_go($node) -- one link to $node is gone: this is no consumer of it,
    # unless another link is left (a print of a call's value that stood on it).
    method _let_go($node) {
        return unless blessed($node);
        $node->remove_consumer($self) unless grep { blessed($_) && refaddr($_) == refaddr($node) } $inputs->@*, $mem_in, $control_in;
        return;
    }

    # ---------------------------------------------------------------------
    # QUESTIONS A BACKEND ASKS OF A NODE. Each is answered from the node, its
    # inputs and its consumers alone, so it belongs to the node: T2 asked them
    # as subs of its own (2026-11-14, step 1a of retiring the fallback), where
    # the next backend could not reach them. The answer here is every node's
    # that does not say otherwise; a class that answers differently overrides.
    # ---------------------------------------------------------------------

    # is_pinned -> true for a node on the control chain (it has a control_in).
    method is_pinned() { return blessed($control_in) ? 1 : 0 }

    # is_memory_version -> true for a MEMORY VERSION: MemStart, a store, a
    # call made as a statement, a memory phi -- a node a read of memory reads
    # at. The wire says so (mem_out); MemStart and a memory Phi by their op.
    method is_memory_version() { return $mem_out ? 1 : 0 }

    # memory_operand -> the memory version this node reads or follows: its
    # named memory edge (mem_in), never one of its inputs. Undef for a node
    # that touches no memory.
    method memory_operand() { return $mem_in }

    # reads_class -> true for a read of what a reference is blessed into
    # (ref, blessed): the state a bless replaces.
    method reads_class() { return 0 }

    # makes_the_same -> true where making this value again, anywhere its
    # inputs are, gives the same value: it reads no memory, writes nothing and
    # cannot die (a constant, an %ENV read, a // or a . of such). The classes
    # that answer yes say so; all_made_the_same asks it of every input too.
    method makes_the_same() { return 0 }
    method all_made_the_same($seen = {}) {
        return 1 if $seen->{ refaddr($self) }++;
        return $self->makes_the_same && !grep { blessed($_) && !$_->all_made_the_same($seen) } $self->inputs->@*;
    }

    # Questions of one kind of node, answered no by every other, so a caller
    # holding any node may ask. The classes that answer yes say what each is.
    method is_package_scalar()    { return 0 }       # EntryDef
    method is_package_aggregate() { return 0 }       # EntryDef
    method is_argv()              { return 0 }       # EntryDef
    method is_isa_array()         { return 0 }       # EntryDef
    method is_my_hash()           { return 0 }       # LexicalAccess
    method is_my_array()          { return 0 }       # LexicalAccess
    method is_named_hash()        { return 0 }       # LexicalAccess, HashLiteral
    method is_array_deref()       { return 0 }       # PostfixDeref
    method is_arg_element()       { return 0 }       # Subscript
    method is_args_list_assign()  { return 0 }       # Assign
    method binds_a_list()         { return 0 }       # Assign
    method stored_whole_into()    { return undef }   # ArrayLiteral, HashLiteral

    # const_choices -> the strings this value can be where it is made of
    # constants: a constant, a concatenation of such, a choice (?:) of such.
    # () for anything else.
    method const_choices() { return () }

    # const_pattern -> the one string this value is where it is folded to
    # constants (a string, or strings joined), else undef.
    method const_pattern() { return undef }

    # makes_a_string -> 1 where what makes this value makes a string, never a
    # qr value: input (%ENV), a concatenation, a constant, a builtin returning
    # a string, a default of those.
    method makes_a_string() { return 0 }

    # successors -> the nodes whose control is this one, each once.
    method successors() {
        my %seen;
        return grep { blessed($_) && $_->can('control_in') && blessed($_->control_in)
                      && refaddr($_->control_in) == refaddr($self) && !$seen{ refaddr($_) }++ }
               $consumers->@*;
    }

    # successors_by_input -> the nodes that take this one as an input (an If's
    # or a Loop's Projs), each once.
    method successors_by_input() {
        my %seen;
        return grep { blessed($_) && ( grep { blessed($_) && refaddr($_) == refaddr($self) } $_->inputs->@* ) && !$seen{ refaddr($_) }++ }
               $consumers->@*;
    }

    # memory_phis -> the memory phis merging at this node (a Region's, a
    # Loop's; no other node is a phi's region), each once.
    method memory_phis() {
        my %seen;
        return grep { $_->operation eq 'Phi' && blessed($_->region) && refaddr($_->region) == refaddr($self)
                      && $_->memory && !$seen{ refaddr($_) }++ }
               grep { blessed($_) } $consumers->@*;
    }

    # only_in_choices -> true when every use of this value is under a choice:
    # what perl may not read at all. One use under none, and perl reads it. (A
    # phi chooses nothing: control does, and its way in is read on that way. A
    # value listing no use -- a Coerce print takes -- is one read: not known to
    # be under a choice.)
    method only_in_choices($seen = {}) {
        return 1 if $seen->{ refaddr($self) }++;
        return 0 unless grep { blessed($_) } $consumers->@*;
        for my $c (grep { blessed($_) } $consumers->@*) {
            next if $c->_is_choice;
            return 0 if $c->is_memory_version || $c->operation =~ /\A(?:Return|Print|If|Phi)\z/ || !$c->only_in_choices($seen);
        }
        return 1;
    }
    method _is_choice() {
        return $self->operation =~ /\A(?:TernaryExpr|And|Or|DefinedOr)\z/ ? 1 : 0;
    }

    # choices_over -> the outermost choices this value is under, each itself
    # under none.
    method choices_over($seen = {}) {
        return map { $_->_is_choice && !$_->only_in_choices ? $_ : $_->choices_over($seen) }
            grep { blessed($_) && !$seen->{ refaddr($_) }++ } $consumers->@*;
    }
}
