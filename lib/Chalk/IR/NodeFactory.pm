# ABOUTME: Factory for Chalk IR nodes with hash consing for data nodes.
# ABOUTME: make() deduplicates data nodes by content hash; make_cfg() creates unique CFG nodes.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Node::Constant;
use Chalk::IR::Node::Phi;
use Chalk::IR::Node::Add;
use Chalk::IR::Node::Subtract;
use Chalk::IR::Node::Multiply;
use Chalk::IR::Node::Divide;
use Chalk::IR::Node::Modulo;
use Chalk::IR::Node::Power;
use Chalk::IR::Node::Concat;
use Chalk::IR::Node::NumEq;
use Chalk::IR::Node::NumNe;
use Chalk::IR::Node::NumLt;
use Chalk::IR::Node::NumGt;
use Chalk::IR::Node::NumLe;
use Chalk::IR::Node::NumGe;
use Chalk::IR::Node::NumCmp;
use Chalk::IR::Node::StrEq;
use Chalk::IR::Node::StrNe;
use Chalk::IR::Node::StrLt;
use Chalk::IR::Node::StrGt;
use Chalk::IR::Node::StrLe;
use Chalk::IR::Node::StrGe;
use Chalk::IR::Node::StrCmp;
use Chalk::IR::Node::And;
use Chalk::IR::Node::Or;
use Chalk::IR::Node::BitAnd;
use Chalk::IR::Node::BitOr;
use Chalk::IR::Node::BitXor;
use Chalk::IR::Node::LeftShift;
use Chalk::IR::Node::RightShift;
use Chalk::IR::Node::Assign;
use Chalk::IR::Node::Repeat;
use Chalk::IR::Node::Match;
use Chalk::IR::Node::NotMatch;
use Chalk::IR::Node::DefinedOr;
use Chalk::IR::Node::Xor;
use Chalk::IR::Node::Range;
use Chalk::IR::Node::Yada;
use Chalk::IR::Node::IsaOp;
use Chalk::IR::Node::Not;
use Chalk::IR::Node::Negate;
use Chalk::IR::Node::Complement;
use Chalk::IR::Node::Defined;
use Chalk::IR::Node::UnaryPlus;
use Chalk::IR::Node::Ref;
use Chalk::IR::Node::RefType;
use Chalk::IR::Node::Count;
use Chalk::IR::Node::Length;
use Chalk::IR::Node::Slice;
use Chalk::IR::Node::LexicalAccess;
use Chalk::IR::Node::FieldAccess;
use Chalk::IR::Node::FieldInit;
use Chalk::IR::Node::NewObject;
use Chalk::IR::Node::EntryDef;
use Chalk::IR::Node::ArgsSource;
use Chalk::IR::Node::Parameter;
use Chalk::IR::Node::Subscript;
use Chalk::IR::Node::Call;
use Chalk::IR::Node::HashLiteral;
use Chalk::IR::Node::ArrayLiteral;
use Chalk::IR::Node::Interpolate;
use Chalk::IR::Node::AnonSub;
use Chalk::IR::Node::RegexMatch;
use Chalk::IR::Node::RegexSubst;
use Chalk::IR::Node::RegexCapture;
use Chalk::IR::Node::Print;
use Chalk::IR::Node::EnvRead;
use Chalk::IR::Node::SubDefined;
use Chalk::IR::Node::TryCatch;
use Chalk::IR::Node::PostfixDeref;
use Chalk::IR::Node::CompoundAssign;
use Chalk::IR::Node::BacktickExpr;
use Chalk::IR::Node::VarDecl;
use Chalk::IR::Node::ListAssign;
use Chalk::IR::Node::TernaryExpr;
use Chalk::IR::Node::StructRef;
use Chalk::IR::Node::StructFieldAccess;
use Chalk::IR::Node::Start;
use Chalk::IR::Node::MemStart;
use Chalk::IR::Node::Return;
use Chalk::IR::Node::Unwind;
use Chalk::IR::Node::Exc;
use Chalk::IR::Node::If;
use Chalk::IR::Node::Proj;
use Chalk::IR::Node::Region;
use Chalk::IR::Node::Loop;
use Chalk::IR::Node::ExpressionList;
use Chalk::IR::Node::Coerce;
use Chalk::IR::Node::ListAppend;
use Chalk::IR::Node::MakeCell;
use Chalk::IR::Node::CellRead;
use Chalk::IR::Node::CellWrite;
use Chalk::IR::Node::CellParam;
use Chalk::IR::Node::Exists;
use Chalk::IR::Node::Delete;
use Chalk::IR::Node::ElemRestore;
use Chalk::IR::Node::ScopeDrop;
use Chalk::IR::Node::EntryWrite;
use Chalk::IR::Node::LocalAlias;
use Chalk::IR::Node::Lvalue;
use Chalk::IR::Node::PackageMark;
use Chalk::IR::Node::Leave;
use Chalk::IR::Node::Increment;
use Chalk::IR::Node::Transliterate;
use Chalk::IR::Node::TransliterateCount;
use Chalk::IR::Node::Wantarray;
use Chalk::IR::Node::Chomp;
use Chalk::IR::Node::ChompValue;
use Chalk::IR::Node::Copy;
use Chalk::IR::Node::AliasList;
use Chalk::IR::Node::ReadOnly;
use Chalk::IR::Node::RegexSubstCount;

my %DATA_CLASSES = map { $_ => "Chalk::IR::Node::$_" } qw(
    Constant Phi
    Add Subtract Multiply Divide Modulo Power Concat
    NumEq NumNe NumLt NumGt NumLe NumGe NumCmp
    StrEq StrNe StrLt StrGt StrLe StrGe StrCmp
    And Or BitAnd BitOr BitXor LeftShift RightShift
    Assign Repeat Match NotMatch DefinedOr Xor Range Yada IsaOp
    Not Negate Complement Defined UnaryPlus Ref RefType Length Count
    LexicalAccess FieldAccess FieldInit NewObject EntryDef ArgsSource Parameter Subscript Slice
    Call HashLiteral ArrayLiteral
    Interpolate AnonSub
    RegexMatch RegexSubst RegexCapture Print EnvRead SubDefined TryCatch
    PostfixDeref CompoundAssign BacktickExpr VarDecl ListAssign
    TernaryExpr StructRef StructFieldAccess
    ExpressionList ListAppend
    MakeCell CellRead CellWrite CellParam
    Exists Delete ElemRestore ScopeDrop EntryWrite LocalAlias Lvalue PackageMark Leave Increment
    Transliterate TransliterateCount Wantarray Chomp ChompValue RegexSubstCount
    Start MemStart Return Unwind
    Coerce Copy ReadOnly AliasList
);

# CFG ops that are NEVER hash-consed via make_cfg (each call allocates fresh).
# Start/Return/Unwind appear in %DATA_CLASSES too — they are hash-consed when
# constructed via make() (legacy Bootstrap API shape) but allocated fresh
# when constructed via make_cfg() (every call gets a unique cfg_counter id).
# Callers picking between the two pick by semantic intent: make() for shared
# entry/exit/sentinel positions, make_cfg() for per-statement control nodes.
my %CFG_CLASSES = map { $_ => "Chalk::IR::Node::$_" } qw(
    Start Return Unwind If Proj Region Loop Exc
);

# %ROUTED_CFG is DELETED. It listed the ops with "CFG semantics (per-position
# identity, never hash-consed by content) but constructed via make() rather
# than make_cfg()" — a restatement of per-call identity for If/Proj/Region/
# Phi/Loop, each of which now declares `sub identity_kind { 'per_call' }` on
# its own class. make() asks the type once instead of consulting a table that
# had to be kept in step with those classes by hand.

# Per-op input-keyword mapping. Mirrors Bootstrap's %INPUT_SPECS:
# Actions.pm passes named params (control => ..., condition => ...,
# value => ...) and make() translates those into inputs => [...] in the
# order listed. Applies to both ROUTED_CFG ops and hash-consed CFG-like
# ops (Return/Unwind), so callers can use either inputs => [...] or
# named-keyword shape — typed factory handles both.
my %INPUT_SPECS = (
    If     => ['control', 'condition'],
    Proj   => ['source'],
    Region => ['controls'],
    Loop   => ['entry_ctrl', 'backedge_ctrl'],
    Return => ['value'],   # though Actions uses inputs => [$ctrl, $val]
    Unwind => ['value'],
    # Phi has its own handler at make() top
);

class Chalk::IR::NodeFactory {
    # Statement-effect ops: ops whose occurrences are distinct side effects
    # (a store, a call, a substitution, a guarded block — and a MATCH: it
    # executes against its subject and writes capture state, so two
    # textually-identical matches at different program points are distinct
    # effects with their own capture records; likewise qx``). control_in is
    # excluded from the content hash, so hash-consing these would collapse
    # two textually-identical effects into one node and silently drop or
    # stale-serve the second (whole-branch review C3; 019eb6ff item 1).
    # This table NO LONGER decides identity. make() asks the type
    # (Chalk::IR::Node::identity_kind); every op named here declares
    # `per_call` on its own class, and t/bootstrap/ir/node-identity-kind.t
    # pins that make()'s observed behaviour matches what the types say.
    #
    # What it still answers is a DIFFERENT question — which ops the Block
    # control-chain fixup in Actions.pm threads via set_control_in, and which
    # the LLVM backend's chain/branch collectors treat as statement-position
    # body members (via is_statement_node below, which is this set plus
    # VarDecl). That question is step 3's, and it is not the same as identity:
    # VarDecl is a statement node but not in this table, and Unwind is fixed
    # and effectful yet deliberately absent. See Chalk::IR::Node::is_fixed.
    our %STATEMENT_EFFECT_OPS = map { $_ => 1 } qw(
        Assign CompoundAssign RegexSubst TryCatch Call
        RegexMatch Match NotMatch BacktickExpr Print
        EntryWrite Delete ElemRestore ScopeDrop LocalAlias Transliterate
        CellWrite
    );
    # CellWrite: a store to a captured variable is a statement of its arm --
    # left out, an arm's `$t = 5` in a closure was dropped (printed 0).

    # %ALLOC_OPS is DELETED. It named ArrayRef/HashRef as per-call because each
    # occurrence ALLOCATES — `[1,2]` and `[1,2]` are two distinct arrays, and
    # hash-consing them to one node made one malloc that the two "distinct"
    # refs silently aliased (019eb6ff item 4). Both classes now declare
    # `sub identity_kind { 'per_call' }` themselves, which keeps the reason
    # next to the class it constrains. They remain OUTSIDE
    # %STATEMENT_EFFECT_OPS: allocations are value-producing and are not
    # control-threaded by the Block fixup, which is a different question.

    field %cache;
    field $cfg_counter = 0;

    method _register_consumers($node, %args) {
        my $inputs = $args{inputs} // [];
        for my $input ($inputs->@*) {
            next unless defined $input;
            if ( ref($input) eq 'ARRAY' ) {
                for my $elem ($input->@*) {
                    next unless defined $elem;
                    $elem->add_consumer($node);
                }
            }
            else {
                $input->add_consumer($node);
            }
        }
        # (a memory edge is a use as an input is: the version lists its reader)
        $args{mem_in}->add_consumer($node) if blessed( $args{mem_in} );
    }

    # Permissive node construction. Accepts both data ops (hash-consed by
    # content) and CFG-routed ops (If/Proj/Region/Phi/Loop — allocated
    # fresh per call with a counter-suffixed id, mirroring Bootstrap's
    # %CFG_OPS shape). This matches Bootstrap::IR::NodeFactory::make()'s
    # behavior so Actions.pm can route every call through the typed
    # factory without distinguishing between make() and make_cfg() shapes.
    method make($op_name, %args) {
        # Phi has historical CFG-style identity in Bootstrap (never
        # deduplicated) but Chalk::IR::Node::Phi takes `region` as a
        # named :param and the values arrayref as `inputs`. Bootstrap's
        # legacy call shape passes `region => ..., values => ...` — keep
        # that shape working here.
        if ($op_name eq 'Phi') {
            my $class = $DATA_CLASSES{Phi};
            my $region = delete $args{region};
            my $values = delete $args{values};
            $cfg_counter++;
            my $id = "Phi#${cfg_counter}";
            my $node = $class->new(
                id     => $id,
                region => $region,
                inputs => (defined $values ? $values : []),
                %args,
            );
            # Register consumers from the values arrayref AND the region.
            # The region is a use-def input even though it's tracked as a
            # named field rather than via inputs() — Bootstrap's
            # %INPUT_SPECS treats it the same way.
            if (defined $region) {
                $region->add_consumer($node);
            }
            if (defined $values) {
                for my $el ($values->@*) {
                    next unless defined $el;
                    $el->add_consumer($node);
                }
            }
            # The JSON loader (Chalk::IR::Loader::_deserialize_graph) builds a
            # deserialized Phi's inputs via `inputs => [...]`, not `values`,
            # so $values is undef on that path and the loop above never
            # runs. Register consumers from the plain `inputs` key too, via
            # the same generic helper make_cfg() uses, so a round-tripped
            # Phi's init input gets back-registered. Mutually exclusive with
            # the $values branch above (a caller passes one key or the
            # other, never both) and safe against the loader's deferred
            # loop-Phi backedge patch: the forward-referenced backedge is
            # excluded from `inputs` at construction time and wired later
            # via Phi::set_backedge, which does its own add_consumer.
            elsif (defined $args{inputs}) {
                $self->_register_consumers($node, inputs => $args{inputs});
            }
            $cache{$id} = $node;
            return $node;
        }

        # Routed-CFG ops: allocated fresh, never hash-consed. They have
        # CFG semantics (distinct positions in control flow) but used to
        # be constructed via Bootstrap::make() rather than make_cfg.
        # Treat them like make_cfg() for identity, like make() for caller
        # convenience.
        # Translate Bootstrap's named-input keywords into inputs => [...]
        # in declared order. Applies to any op with an INPUT_SPECS entry;
        # callers using inputs => [...] directly pass through unchanged.
        # Mirrors Bootstrap::IR::NodeFactory::make's behavior.
        if (exists $INPUT_SPECS{$op_name} && !exists $args{inputs}) {
            my @inputs;
            for my $name ($INPUT_SPECS{$op_name}->@*) {
                push @inputs, delete $args{$name};
            }
            $args{inputs} = \@inputs;
        }

        # The former %ROUTED_CFG, VarDecl and ListAssign branches are GONE.
        # Each was a hand-maintained restatement of "this op gets per-call
        # identity", and each of those classes now declares it itself
        # (If/Proj/Region/Loop/Phi/VarDecl/ListAssign all report per_call).
        # What the ROUTED_CFG branch uniquely supplied was the CLASS LOOKUP —
        # If/Proj/Region/Loop live in %CFG_CLASSES and not %DATA_CLASSES — so
        # the lookup below consults both maps and the identity decision is made
        # once, from the type.

        # Everything else asks the TYPE. identity_kind is a class method (a
        # plain `sub` in the class block) precisely so it can be consulted
        # HERE — before any node exists, because a node's id is fixed at new().
        #
        # This replaces the former %STATEMENT_EFFECT_OPS / %ALLOC_OPS branch:
        # every Assign (scalar rebind, element store, field store),
        # CompoundAssign, RegexSubst, TryCatch, and Call — any dispatch kind —
        # is a distinct side effect at its own control position, and each of
        # those classes now says so itself. Allocations (ArrayRef/HashRef) are
        # per-call for a different reason that lands in the same place: `[1,2]`
        # and `[1,2]` are two distinct arrays, so hash-consing them made one
        # malloc that two "distinct" refs silently aliased (019eb6ff item 4).
        my $class = $DATA_CLASSES{$op_name} // $CFG_CLASSES{$op_name}
            or die "Unknown data node operation: $op_name";

        if ($class->identity_kind eq 'per_call') {
            $cfg_counter++;
            my $id = "${op_name}#${cfg_counter}";
            my $node = $class->new( id => $id, %args );
            $self->_register_consumers($node, %args);
            $cache{$id} = $node;
            return $node;
        }

        # Create a temp node to compute content_hash
        my $tmp = $class->new( id => '_tmp', %args );
        my $hash = $tmp->content_hash();

        # Return cached node if one exists with this hash
        return $cache{$hash} if exists $cache{$hash};

        # On miss: re-create with content hash as id
        my $node = $class->new( id => $hash, %args );
        $self->_register_consumers($node, %args);
        $cache{$hash} = $node;
        return $node;
    }

    # identity_of($op) -> its class's identity_kind: 'per_call' (each make()
    # a node of its own) or 'hash_consed'.
    method identity_of($op_name) {
        my $class = $DATA_CLASSES{$op_name} // $CFG_CLASSES{$op_name}
            or die "Unknown data node operation: $op_name";
        return $class->identity_kind;
    }

    # Construct a data node WITHOUT hash-consing, even when its op would
    # normally dedupe by content_hash. B::SoN's FromOptree scout walk (a
    # throwaway pre-pass detecting loop-carried slot mutation) builds
    # placeholder Constants that must stay independently identifiable by
    # object identity even when their content (e.g. value => 'scout') is
    # identical across placeholders — hash-consing them to one node would
    # silently break the mutation check ($after != $ph). Mirrors
    # SoN::IR::NodeFactory::make_unique.
    method make_unique($op_name, %args) {
        my $class = $DATA_CLASSES{$op_name}
            or die "Unknown data node operation: $op_name";
        $cfg_counter++;
        my $id = "${op_name}#unique${cfg_counter}";
        my $node = $class->new( id => $id, %args );
        $self->_register_consumers($node, %args);
        $cache{$id} = $node;
        return $node;
    }

    method make_cfg($op_name, %args) {
        my $class = $CFG_CLASSES{$op_name}
            or die "Unknown CFG node operation: $op_name";

        $cfg_counter++;
        my $id = "${op_name}#${cfg_counter}";
        my $node = $class->new( id => $id, %args );
        $self->_register_consumers($node, %args);
        return $node;
    }

    # Cache inspection / mutation API used by passes that walk the
    # full set of constructed data nodes (e.g. DCE). Mirrors the
    # Bootstrap factory's interface so passes can operate on either.
    # Cache keys are content_hash strings (same as each node's id()).
    method all_node_ids() {
        return [keys %cache];
    }

    method get_node($id) {
        return $cache{$id};
    }

    method remove_node($id) {
        my $node = delete $cache{$id};
        return defined $node ? 1 : 0;
    }

    method node_count() {
        return scalar keys %cache;
    }
}

# is_statement_node($op) -> bool
# True for ops the backend collectors treat as statement-position body
# members: VarDecl plus every statement-effect op (the shared
# %STATEMENT_EFFECT_OPS table). NOT control flow (If/Loop) — callers that
# also collect control add those explicitly. One predicate so adding an op
# to the table is a single-site change, not a sweep across the collectors.
sub Chalk::IR::NodeFactory::is_statement_node ($op) {
    return 0 unless defined $op;
    return 1 if $op eq 'VarDecl';
    return exists $Chalk::IR::NodeFactory::STATEMENT_EFFECT_OPS{$op} ? 1 : 0;
}
