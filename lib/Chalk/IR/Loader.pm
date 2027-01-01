# ABOUTME: The loader: inflates B::SoN's wire (Sereal, or already decoded) into Chalk::IR::Graphs.
# ABOUTME: Class methods: to_wire(\%named_graphs), the wire as perl data, and load($wire), its graphs.

use 5.42.0;
use utf8;
use experimental 'class';

class Chalk::IR::Loader;

use Chalk::Sereal::Decoder ();
use Chalk::IR::Graph;
use Chalk::IR::NodeFactory;
use Chalk::IR::Analysis::Calls;
use Chalk::IR::Analysis::Ranges;
use Chalk::IR::Transform::Coercions;
use Chalk::IR::Transform::Pi;
use Chalk::IR::Transform::UnreadPhis;
use Chalk::IR::Analysis::Flow;
use Chalk::IR::Node::Coerce;   # _insert_str_coercions builds these directly
use Chalk::IR::Value;   # for `isa Chalk::IR::Value`
use Chalk::IR::Loader::WireReads;   # L12-L14, what a node reads
use Chalk::IR::Loader::WireCheck;   # what the wire cannot order, refused
use Chalk::IR::Loader::WireInvariant; # a v2 wire's memory edges, checked
use Chalk::IR::Loader::WireAliases;   # L11: an alias carried as a value is private

# (a wire's node, before it is one of the graph's)
sub _is_untyped ($nd) { return !$nd->{stamp} || $nd->{stamp}->is('Unknown') }

# CFG node operations — these carry control tokens and are never hash-consed.
my %CFG_OPS = map { $_ => 1 } qw(Start Return Unwind If Proj Region Loop Exc);


# -----------------------------------------------------------------------
# _extract_fields($node, \%id_remap) — returns a hashref of extra fields
# for nodes that carry them, or undef if no extra fields.
# id_remap is needed for Phi whose region field holds a node reference.
# -----------------------------------------------------------------------
sub _extract_fields ($node, $id_remap) {
    my $op = $node->operation;

    if ($op eq 'Constant') {
        return {
            const_type => $node->const_type,
            value      => defined $node->value ? "${\$node->value}" : undef,
            ( defined $node->flags ? ( flags => $node->flags ) : () ),
        };
    }
    if ($op eq 'AnonSub') {
        # Emitted only when present: a frontend-built AnonSub has no wire
        # name and falls back to per-node identity.
        return { (defined $node->name ? (name => $node->name) : ()) };
    }

    if ($op eq 'Call') {
        return {
            dispatch_kind => $node->dispatch_kind,
            name          => $node->name,
            # Constructor calls (name='new') carry the :param name list; losing
            # it silently re-lowers with no bound params (branch-review I3).
            param_names   => [ ($node->param_names // [])->@* ],
            # Method-dispatch calls name their statically-known class
            # (019eb42a MOP-direct); losing it makes a reloaded call
            # un-lowerable and changes its content hash.
            (defined $node->class_name ? (class_name => $node->class_name) : ()),
            # A folded sort's comparison kind and direction. Losing them makes
            # three different programs one node -- ascending numeric,
            # descending numeric, and a STRING compare all read as `sort` over
            # a list -- so a reloaded graph would lower to whichever the
            # backend guessed. Emitted only when present, so every other Call
            # is byte-identical to before.
            # The callsite's context. Emitted only when the producer stated
            # one: an ABSENT want means perl left entersub's context slot
            # empty (a call in last-operand position, whose context arrives at
            # runtime), which is a different fact from "scalar". Writing a
            # default here would erase that distinction at the seam.
            (defined $node->want ? (want => $node->want) : ()),
            (defined $node->sort_cmp   ? (sort_cmp   => $node->sort_cmp)   : ()),
            (defined $node->sort_order ? (sort_order => $node->sort_order) : ()),
            # paren_form is part of content_hash (Call.pm) -- losing it would
            # change a reloaded call's identity/hash-consing behavior relative
            # to the graph that produced it.
            paren_form => $node->paren_form,
        };
    }
    if ($op eq 'Phi') {
        # (a memory Phi is flagged: wire v2 says it, nothing infers it)
        return { region => $id_remap->{ $node->region->id }, ( $node->memory ? ( memory => true ) : () ) };
    }
    if ($op eq 'Assign' && $node->record) {
        return { record => true };
    }
    if ($op eq 'Proj') {
        return { index => $node->index };
    }
    if ($op eq 'LexicalAccess') {
        return {
            targ   => $node->targ,
            sigil  => $node->sigil,
            symbol => $node->symbol,
            ( $node->shared ? ( shared => 1 ) : () ),
        };
    }
    if ($op eq 'FieldAccess' || $op eq 'FieldInit') {
        return { field_index => $node->field_index, field_stash => $node->field_stash };
    }
    if ($op eq 'NewObject') {
        return { class_name => $node->class_name };
    }
    if ($op eq 'Parameter') {
        return {
            # The INDEX is the identity: a parameter is a value identified by
            # POSITION, and two reads of parameter 0 are one node. The name is
            # debug information; the sigil is what types it, and a slurpy is
            # NOT always an array -- `sub f(%h)` is a hash.
            index => $node->index,
            name  => $node->name,
            sigil => $node->sigil,
        };
    }
    if ($op eq 'EntryDef') {
        return {
            package => $node->package,
            sigil   => $node->sigil,
            symbol  => $node->symbol,
            ( defined $node->metaclass ? ( metaclass => $node->metaclass ) : () ),
        };
    }
    if ($op eq 'CompoundAssign') {
        return { op => $node->op };
    }
    if ($op eq 'PostfixDeref') {
        return { sigil => $node->sigil };
    }
    if ($op eq 'RegexMatch') {
        return {
            pattern => $node->pattern,
            flags   => $node->flags,
            ( $node->code_bodies ? ( code_bodies => [ $node->code_bodies->@* ] ) : () ),
        };
    }
    if ($op eq 'RegexSubst') {
        return {
            pattern     => $node->pattern,
            replacement => $node->replacement,
            flags       => $node->flags,
        };
    }
    if ($op eq 'RegexCapture') {
        return { n => $node->n };
    }
    if ($op eq 'EnvRead') {
        return { key => $node->key };
    }
    if ($op eq 'VarDecl') {
        return { scope => $node->scope };
    }
    if ($op eq 'Match' && ( defined $node->flags || $node->code_bodies )) {
        return { ( defined $node->flags ? ( flags => $node->flags ) : () ),
                 ( $node->code_bodies ? ( code_bodies => [ $node->code_bodies->@* ] ) : () ) };
    }
    if ($op eq 'Coerce') {
        return {
            from_repr => $node->from_repr,
            to_repr   => $node->to_repr,
        };
    }
    # The fields the loader reads for these ops (_deserialize_graph), written
    # under the same keys so a graph round-trips whole.
    if ($op eq 'Count')         { return { ( $node->presence_test ? ( presence_test => 1 ) : () ) } }
    if ($op eq 'ScopeDrop')     { return { ( $node->handed_on ? ( handed_on => 1 ) : () ) } }
    if ($op eq 'ReadOnly') {
        return { if_false => $node->if_false ? 1 : 0 };
    }
    if ($op =~ /\A(?:Exists|Delete|ElemRestore|Chomp|ChompValue)\z/) {
        return { ( defined $node->kind ? ( kind => $node->kind ) : () ) };
    }
    if ($op eq 'CellParam') {
        return { index => $node->index, ( defined $node->name ? ( name => $node->name ) : () ) };
    }
    if ($op eq 'MakeCell') {
        return { ( defined $node->cell_name ? ( cell_name => $node->cell_name ) : () ),
                 captured_written => $node->captured_written ? 1 : 0,
                 ( $node->fresh_each_pass ? ( fresh_each_pass => 1 ) : () ) };
    }
    if ($op eq 'EntryWrite')    { return { binds => $node->binds ? 1 : 0, ( $node->local ? ( local => 1 ) : () ) } }
    if ($op eq 'LocalAlias')    { return { ( defined $node->name ? ( name => $node->name ) : () ) } }
    if ($op eq 'Lvalue')        { return { kind => $node->kind } }
    if ($op eq 'PackageMark')   { return { package => $node->package } }
    if ($op eq 'Leave')         { return { kind => $node->kind, label => $node->label } }
    if ($op eq 'SubDefined') {
        return { name => $node->name, answer => $node->answer, unless => [ ( $node->unless // [] )->@* ] };
    }
    if ($op eq 'Transliterate') {
        return { from => $node->from, to => $node->to, flags => $node->flags };
    }
    return undef;
}

# -----------------------------------------------------------------------
# This is the cross-repo walk-order contract; the corpus gate enforces it.
# perl5-son's SoN::Serialize::JSON carries a duplicated copy of this function
# (deliberately — the repos are divorced); the gate keeps them honest.
#
# _all_nodes_topo($graph_or_nodes) — return all nodes in topological order.
# Accepts either a Chalk::IR::Graph (calls ->nodes) or a plain arrayref of
# already-reachable nodes (a caller that computed its own reachable set via
# a full inputs+consumers BFS, e.g. a producer whose graph was never
# incrementally merge()'d into a Graph's own membership cache). Graph->nodes
# does a DFS over inputs[] only; Phi nodes reference a region via a separate
# field (not inputs[]), so Region may appear after Phi in the base list.
# This function re-sorts to ensure Phi region references are always
# serialized before their Phi nodes.
# -----------------------------------------------------------------------
sub _all_nodes_topo ($graph_or_nodes) {
    my $base = ref($graph_or_nodes) eq 'ARRAY'
        ? $graph_or_nodes
        : $graph_or_nodes->nodes;

    # Collect any Phi region nodes AND control_in-linked nodes not already in
    # the base list. Graph::nodes()'s membership cache is seeded by
    # merge()/_seed() and its consumer walk is filtered to cached members
    # (Graph.pm's `in_cache` check) -- a node reachable ONLY via a control_in
    # edge (produce-time control: set_control_in registers the use-def edge
    # via add_consumer, but never merge()s the node into the graph's own
    # cache) is invisible to that walk and would silently vanish from the
    # serialized output. Two distinct shapes need adding:
    #   (a) a node whose control predecessor is missing (walk control_in
    #       BACKWARD from every base node -- e.g. a void statement-effect
    #       Call reached only via a Return's control_in); and
    #   (b) a node that is itself missing because its only inbound edge is
    #       ITS OWN control_in pointing at an already-reachable node (e.g. a
    #       loop condition whose control_in is the Loop, but nothing's
    #       inputs() reference the condition) -- walk FORWARD via consumers()
    #       and keep any consumer whose control_in points back at the node
    #       being walked.
    # Fixpoint both directions together (an added node can itself expose
    # further control_in-only neighbors) until nothing new is found.
    my %seen = map { $_->id => 1 } $base->@*;
    my @extra;
    my @frontier = $base->@*;
    while (@frontier) {
        my @next_frontier;
        for my $node (@frontier) {
            if ($node->operation eq 'Phi') {
                my $region = $node->region;
                if (defined $region && !$seen{ $region->id }++) {
                    push @extra, $region;
                    push @next_frontier, $region;
                }
            }
            # (a) backward: this node's own control predecessor, and the
            # memory version it names.
            for my $back (grep { blessed($_) } ( $node->can('control_in') ? $node->control_in : () ),
                                               ( $node->can('mem_in') ? $node->mem_in : () )) {
                next if $seen{ $back->id }++;
                push @extra, $back;
                push @next_frontier, $back;
            }
            # (b) forward: a consumer whose control_in IS this node.
            if ($node->can('consumers')) {
                for my $c ($node->consumers->@*) {
                    next unless blessed($c);
                    next unless $c->can('control_in') && defined $c->control_in
                        && $c->control_in->id eq $node->id;
                    next if $seen{ $c->id }++;
                    push @extra, $c;
                    push @next_frontier, $c;
                }
            }
        }
        @frontier = @next_frontier;
    }

    # Always re-sort via DFS post-order so that Phi regions are guaranteed
    # to precede their Phi nodes (region is a predecessor, not in inputs[]).
    my @all = grep { blessed($_) } ($base->@*, @extra);
    my %visited;
    my %in_progress;
    my @order;

    # Predecessors of a node are its inputs plus, for Phi, its region, plus
    # (control-aware topo) its control_in edge when it has one. A node whose
    # ONLY inbound edge is control_in (e.g. a void statement-effect Call with
    # no data consumer) has no ordering constraint from inputs() alone and
    # could otherwise be emitted AFTER whatever reads it via control_in (e.g.
    # a Return whose control_in it is) -- a genuine forward reference the
    # loader would reject. Adding control_in as a predecessor here forces it
    # to be visited (and thus emitted) before its control_in consumer,
    # exactly like any other producer edge. control_in never closes a cycle
    # back through itself the way a loop Phi's backedge does (it is a
    # straight-line control chain: Start -> effect -> effect -> ... ->
    # Return/Loop), so no cycle-cut exclusion is needed here.
    #
    # A LOOP header Phi's second input (inputs[1], the back-edge value) is
    # the cycle-closing edge: it necessarily forward-references in any
    # serialization order (the loader defer-patches it via set_backedge once
    # every node exists). Treating it as an ordinary predecessor to visit
    # eagerly picks whichever side of the Phi<->backedge cycle the caller's
    # (unordered) input list happens to reach first: if the Phi is visited
    # before the value that reads it (e.g. an Add computing the next
    # iteration), descending into the backedge hits that Add's in-progress
    # cycle guard and lets the Add finish -- and get appended -- BEFORE the
    # Phi, producing a genuine (non-sanctioned) forward reference. Exclude
    # the backedge from a loop Phi's predecessors so only its init input
    # (inputs[0]) and region are visited eagerly, mirroring the
    # pre-unification SoN::IR::Graph::nodes() cycle-cut. A MERGE Phi (region
    # is a Region, not a Loop) has no such cycle and keeps both inputs.
    my $predecessors = sub ($n) {
        my @in = $n->inputs->@*;
        if ($n->operation eq 'Phi' && defined $n->region
                && $n->region->operation eq 'Loop') {
            @in = ($in[0]);
        }
        # (and a Loop's back input, the control its pass ends at: the
        # `loop` profile's other forward reference)
        @in = ($in[0]) if $n->operation eq 'Loop';
        my @preds = grep { defined $_ && blessed($_) } @in, ( $n->can('mem_in') ? $n->mem_in : () );
        if ($n->operation eq 'Phi' && defined $n->region) {
            push @preds, $n->region;
        }
        if ($n->can('control_in') && defined $n->control_in) {
            push @preds, $n->control_in;
        }
        return @preds;
    };

    my $visit;
    $visit = sub ($n) {
        return unless blessed($n);
        return if $visited{ $n->id };
        return if $in_progress{ $n->id };   # cycle guard
        $in_progress{ $n->id } = 1;
        for my $pred ($predecessors->($n)) {
            $visit->($pred);
        }
        delete $in_progress{ $n->id };
        $visited{ $n->id } = 1;
        push @order, $n;
    };

    for my $node (@all) {
        $visit->($node);
    }

    return \@order;
}

# -----------------------------------------------------------------------
# _serialize_graph($graph) — returns a Perl data structure for one graph.
# -----------------------------------------------------------------------
sub _serialize_graph ($graph) {
    my $topo_nodes = _all_nodes_topo($graph);

    # Build positional ID remap: node->id => positional index (0, 1, 2, ...)
    my %id_remap;
    my $pos = 0;
    for my $node ($topo_nodes->@*) {
        $id_remap{ $node->id } = $pos++;
    }

    # Emit each node
    my @nodes;
    for my $node ($topo_nodes->@*) {
        my @inputs = map { $id_remap{ $_->id } } grep { blessed($_) } $node->inputs->@*;
        my $fields = _extract_fields($node, \%id_remap);

        my %entry = (
            id     => $id_remap{ $node->id },
            op     => $node->operation,
            inputs => \@inputs,
        );
        $entry{fields} = $fields if defined $fields;
        # THE TYPE AXIS. Emitted here because a graph that loses its types on
        # the way out is not serialized, only sketched.
        #
        # This was missing entirely: `stamp` appeared nowhere in to_wire, so
        # every type a graph carried was dropped at serialization. The load
        # side has always read the field -- B::SoN sends it -- which is how the
        # asymmetry survived: the wire schema had the key, and only chalk's
        # emitter never wrote it. Measured by round-tripping producer wire
        # (t/bootstrap/ir/loader-reproduces-the-wire.t): 27 stamps lost across
        # four small programs.
        #
        # It matters most where there is no B::SoN at all. `to_wire` is the
        # SELF-HOSTING output path, so a serializer that cannot express types
        # means chalk cannot hand a typed graph to anything -- including a
        # future chalk.
        #
        # Absence stays ABSENT rather than becoming null: the load side
        # distinguishes "no stamp" from "stamped Unknown", and a key that is
        # always present would erase that distinction.
        $entry{stamp} = $node->stamp if $node->stamp;
        # Produce-time control: emit the control_in edge as its own wire key
        # so load can decode it back onto control_in directly, instead
        # of the old convention of flattening control into inputs[0] plus a
        # transitional producer-side marker table. _all_nodes_topo's control-
        # aware walk (membership fixpoint + control_in-as-predecessor
        # ordering) guarantees a node's control predecessor is always
        # captured, and always emitted before it, whenever the node itself
        # is -- so the referenced index always resolves on load.
        if ($node->can('control_in') && defined $node->control_in
                && exists $id_remap{ $node->control_in->id }) {
            $entry{control_in} = $id_remap{ $node->control_in->id };
        }
        # WIRE V2's memory edges: the version a node reads or follows, and
        # whether it is one.
        $entry{mem_in} = $id_remap{ $node->mem_in->id }
            if $node->can('mem_in') && blessed($node->mem_in) && exists $id_remap{ $node->mem_in->id };
        $entry{mem_out} = true if $node->can('mem_out') && $node->mem_out;
        # Region.head -> the owning If/Loop, set at produce time (FromOptree's
        # StackSim::merge / _build_single_exit / Loop exit-Region sites; the
        # hand-written frontend's IfStatement/loop actions via set_region).
        # An If/Loop is always a control predecessor of the Region it owns,
        # so it is always already in the topo order (and hence in %id_remap)
        # by the time the Region itself is emitted -- no forward-ref defer-
        # patch needed (unlike the loop-Phi backedge).
        if ($node->operation eq 'Region' && defined $node->head
                && exists $id_remap{ $node->head->id }) {
            $entry{head} = $id_remap{ $node->head->id };
        }

        push @nodes, \%entry;
    }

    # Find start node positional ID
    my $start_pos = $id_remap{ $graph->start->id };

    # Find return node positional IDs
    my @return_pos = map { $id_remap{ $_->id } } $graph->returns->@*;

    return {
        nodes   => \@nodes,
        start   => $start_pos,
        returns => \@return_pos,
    };
}

# -----------------------------------------------------------------------
# to_wire(\%named_graphs) — serialize named graphs to the wire, as perl data.
# -----------------------------------------------------------------------
# _memory_free($graph) -> true for a wire graph that touches no memory: no
# node names a version or is one (mem_in, mem_out, MemStart, a memory Phi),
# and none is of a kind that stores whenever it runs, reads a variable that
# lives in memory, or runs a sub (a sub Call, a non-record Assign). Only
# such a graph, of chalk's own writing, is not held to the invariant.
my %MEMORY_KIND = map { ( $_ => 1 ) } qw(MemStart EntryWrite CellWrite CellRead Delete ElemRestore ScopeDrop MakeCell Unwind NewObject FieldInit);
sub _memory_free ($g) {
    for my $n ( ( $g->{nodes} // [] )->@* ) {
        my $f = $n->{fields} // {};
        return false if defined $n->{mem_in} || $n->{mem_out} || $MEMORY_KIND{ $n->{op} // '' };
        return false if ( $n->{op} // '' ) eq 'Phi' && $f->{memory};
        return false if ( $n->{op} // '' ) eq 'Assign' && !$f->{record};
        return false if ( $n->{op} // '' ) eq 'Call' && ( $f->{dispatch_kind} // 'builtin' ) ne 'builtin';
    }
    return true;
}

# to_wire(\%named_graphs) -> the wire, as perl data: what load takes back.
# (Chalk writes no text: B::SoN's wire is Sereal, and a caller wanting
# text encodes this itself.)
sub to_wire ($class, $named_graphs) {
    my %methods;
    for my $name (sort keys $named_graphs->%*) {
        $methods{$name} = _serialize_graph($named_graphs->{$name});
    }

    my $data = {
        version => 2,
        source  => undef,
        methods => \%methods,
        # (chalk's own: its graphs thread no memory, and the loader holds
        # every other wire to the invariant -- load)
        writer  => 'chalk',
    };

    return $data;
}

# -----------------------------------------------------------------------
# _deserialize_graph($method_data) — rebuild a Chalk::IR::Graph from data.
# Handles the full SoN schema. Fields that Chalk nodes don't support
# (e.g., pattern/replacement on RegexMatch/RegexSubst, scope on VarDecl,
# stash_name/var_name on EntryDef) are silently dropped.
# -----------------------------------------------------------------------
sub _deserialize_graph ($method_data) {
    my $factory   = Chalk::IR::NodeFactory->new();
    my @node_data = $method_data->{nodes}->@*;

    my @nodes;  # positional array of created node objects
    my %placed; # (the nodes a wire record already names)
    my @backedge_patches;  # [phi_position, backedge_index] deferred wirings
    my @loop_back_patches; # [loop_position, back control index] (the `loop` profile)

    for my $nd (@node_data) {
        my $op     = $nd->{op};
        my $fields = $nd->{fields} // {};
        # Derived from the op name via %CFG_OPS -- the table that answers this
        # is defined 355 lines above (and to_wire's emit side reads the same
        # table). The wire cfg:true key the emitter still writes is redundant
        # with $op and is ignored here.
        my $is_cfg = exists $CFG_OPS{$op};

        # Resolve inputs from already-created nodes. Nodes are built in array
        # order, so a valid input index is < the current node count; an index at
        # or beyond it is a FORWARD reference that resolves to undef here. The one
        # sanctioned forward edge is a loop Phi's backedge (inputs[1]), deferred
        # and patched below. Any OTHER forward index is a producer ordering bug
        # that would silently become an undef input and crash DEEP in the backend
        # (seen at LLVM.pm before the Graph::nodes DFS fix). Die at the seam,
        # naming the node/slot/index, so a future ordering bug is an immediate,
        # legible loader error rather than an opaque backend crash (zhi 019f26a5).
        my @input_idx = ($nd->{inputs} // [])->@*;
        # (and, on the `loop` profile, a Loop's back input: the last control
        # of its pass, made after it -- L8)
        my $phi_backedge_slot =
            ($op =~ /\A(?:Phi|Loop)\z/ && @input_idx == 2 && $input_idx[1] >= @nodes) ? 1 : -1;
        for my $slot (0 .. $#input_idx) {
            my $idx = $input_idx[$slot];
            next if $slot == $phi_backedge_slot;   # sanctioned deferred backedge
            next if defined $idx && $idx >= 0 && $idx < @nodes;
            die "IR load: node #" . scalar(@nodes) . " ($op) input slot $slot "
              . "references index " . ($idx // 'undef') . ", which is not an "
              . "already-created node (have " . scalar(@nodes) . "); an "
              . "unresolvable forward input reference is a producer ordering bug.";
        }
        my @inputs = map { $nodes[$_] } @input_idx;

        # Build the argument hash, with inputs and any extra fields
        my %args = (inputs => \@inputs);
        # THE MEMORY EDGE (wire v2): the version this node reads or follows;
        # and whether this node is a version. It names one the wire lists
        # before it (B::SoN writes a node's memory before the node; a v1
        # wire, upgraded, could name a merge's memory Phi listed after it --
        # gone with v1, stage 6): a forward one is a producer ordering bug.
        if (defined( my $m = $nd->{mem_in} )) {
            die "IR load: node #" . scalar(@nodes) . " ($op) names memory version $m, which is not an "
              . "already-created node (have " . scalar(@nodes) . ")\n"
                unless $m =~ /\A\d+\z/ && $m < @nodes;
            $args{mem_in} = $nodes[$m];
        }
        $args{mem_out} = 1 if $nd->{mem_out};

        # Merge extra fields based on op type.
        # For fields Chalk nodes don't support, we silently drop them.
        if ($op eq 'Constant') {
            $args{value}      = $fields->{value};
            $args{const_type} = $fields->{const_type} if exists $fields->{const_type};
            $args{flags}      = $fields->{flags} if defined $fields->{flags};
        }
        elsif ($op eq 'AnonSub') {
            # The body's methods key. Without it the node falls back to a
            # construction counter, and a reloaded AnonSub hashes differently
            # from the graph that produced it.
            $args{name} = $fields->{name} if exists $fields->{name};
        }
        elsif ($op eq 'MakeCell') {
            # The captured variable's name, for diagnostics.
            $args{cell_name} = $fields->{cell_name}
                if exists $fields->{cell_name};
            # WHETHER ANY CLOSURE WRITES THROUGH THIS CELL. A read-only capture
            # lowers to a plain value with no allocation, so this decides
            # whether the cell exists at all at runtime.
            #
            # NOT INVENTED WHEN ABSENT. Defaulting a missing flag to false would
            # elide a cell that is in fact written -- dropping the write, a
            # miscompile. The class defaults it to 0 for a frontend-built node
            # with no wire record; a wire that omits it for a real capture is a
            # producer defect, and the honest failure is the missing write
            # showing up in the behavioural corpus rather than a guess here.
            $args{captured_written} = $fields->{captured_written} ? 1 : 0
                if exists $fields->{captured_written};
            # (a variable its loop renews each pass: a cell per pass)
            $args{fresh_each_pass} = 1 if $fields->{fresh_each_pass};
        }
        elsif ($op eq 'CellParam') {
            # Position within the closure's CELL inputs -- not the caller's
            # argument list. See CellParam.pm on why this is not a Parameter.
            $args{index} = $fields->{index} if exists $fields->{index};
            $args{name}  = $fields->{name}  if exists $fields->{name};
        }
        elsif ($op eq 'Call') {
            # eof() is true or false, and four-argument select a count of
            # ready handles; B::SoN leaves both untyped.
            my %typed = (eof => 'Boolean', sselect => 'Int');
            $nd->{stamp} = Chalk::MOP::Type->named( $typed{ $fields->{name} // '' } )
                if ( $fields->{dispatch_kind} // '' ) eq 'builtin' && $typed{ $fields->{name} // '' }
                && _is_untyped($nd);
            $args{dispatch_kind} = $fields->{dispatch_kind};
            $args{name}          = $fields->{name};
            $args{param_names}   = $fields->{param_names}
                if exists $fields->{param_names};
            $args{want}          = $fields->{want} if exists $fields->{want};
            $args{shares_args}   = 1 if $fields->{shares_args};
            $args{string_eval}   = 1 if $fields->{string_eval};
            $args{class_name}    = $fields->{class_name}
                if exists $fields->{class_name};
            $args{paren_form}    = $fields->{paren_form}
                if exists $fields->{paren_form};
            # A folded sort states what it compares and in which direction
            # (perl5-son ebb46f0). The comment above this block -- "for fields
            # Chalk nodes don't support, we silently drop them" -- is exactly
            # how these would go missing, so they are named here rather than
            # left to the default.
            $args{sort_cmp}      = $fields->{sort_cmp}
                if exists $fields->{sort_cmp};
            $args{sort_order}    = $fields->{sort_order}
                if exists $fields->{sort_order};
            # One it does not fold names its comparator's graph, and the
            # package whose $a and $b the comparator reads.
            $args{sort_cmp_body} = $fields->{sort_cmp_body} if exists $fields->{sort_cmp_body};
            $args{sort_package}  = $fields->{sort_package}  if exists $fields->{sort_package};
        }
        elsif ($op eq 'ArrayLiteral' || $op eq 'HashLiteral') {
            $args{symbol} = $fields->{symbol} if defined $fields->{symbol};
        }
        elsif ($op eq 'Phi') {
            $args{region} = $nodes[ $fields->{region} ];
            # A MEMORY PHI IS FLAGGED (wire v2).
            $args{memory} = $fields->{memory} ? 1 : 0;

            # predecessors[i] is the Proj that inputs[i] arrives along, carried
            # as node indices. It makes arm identity a field read instead of a
            # backward control-chain search -- see
            # docs/research/2026-08-18-phi-pairing-should-not-be-a-search.md.
            #
            # Optional on the wire (a loop Phi records none), and dropped
            # wholesale if any index fails to resolve: the consumer pairs by
            # POSITION, so a partial list would silently mis-pair, which is the
            # exact failure this field exists to remove.
            if (my $pred_ix = $fields->{predecessors}) {
                my @preds = map { $nodes[$_] } @$pred_ix;
                $args{predecessors} = \@preds
                    unless grep { !defined } @preds;
            }
            # A loop Phi's backedge input (inputs[1]) may reference a node
            # LATER in the array -- the Phi<->backedge data cycle forces one
            # forward edge in any serialization order, and a forward index
            # resolves to undef in the single pass above. Defer it: construct
            # the Phi with its init input only and wire inputs[1] via
            # set_backedge once every node exists (the same post-construction
            # patch the corpus builder uses for loop_backedge edges).
            my @idx = ($nd->{inputs} // [])->@*;
            if (@idx == 2 && $idx[1] >= @nodes) {
                push @backedge_patches, [ scalar @nodes, $idx[1] ];
                $args{inputs} = [ $inputs[0] ];
            }
        }
        elsif ($op eq 'Return') {
            $args{valueless} = 1 if $fields->{valueless};
        }
        elsif ($op eq 'Assign') {
            $args{targets} = $fields->{targets} if defined $fields->{targets};
            $args{local} = 1 if $fields->{local};
            # A BINDING, NOT A STORE (wire v2 `record`).
            $args{record} = 1 if $fields->{record};
        }
        elsif ($op eq 'ListAppend') {
            $args{collector} = $fields->{collector} if defined $fields->{collector};
        }
        elsif ($op eq 'Proj') {
            $args{index} = $fields->{index};
        }
        elsif ($op eq 'LexicalAccess') {
            $args{targ} = $fields->{targ};
            # REQUIRED, not defaulted, for the reason spelled out on EntryDef
            # below: the sigil is identity-bearing, and defaulting one invents
            # an identity. A wire carrying the pre-split `varname` blob reaches
            # here with no sigil, and must fail LOUDLY rather than hash-cons
            # `$a` and `@a` together.
            die "GAP: LexicalAccess '" . ($fields->{symbol} // '?')
              . "' arrived with no sigil -- the wire predates the sigil/symbol "
              . "split (perl5-son 2aa5fd7), or the producer failed to stamp it."
                unless defined $fields->{sigil};
            $args{sigil}  = $fields->{sigil};
            $args{symbol} = $fields->{symbol};
            # A FILE LEXICAL A NAMED SUB SHARES is a location, read and written
            # through memory -- the backend lowers it to a module global.
            $args{shared} = 1 if $fields->{shared};
            # (1: the program's file; a followed module's path: its own)
            $args{file} = $fields->{file} if $fields->{file};
            # ...and what it holds is whatever was last stored, from any graph:
            # a Scalar, which the backend reads as its Slot. Unknown (nothing
            # typed it) is what a read stamped where no store is in sight says.
            # A `my $x` KEPT IN MEMORY (read at a memory version -- handed to
            # a call) is a location too, and likewise.
            my $location = $fields->{shared} || $fields->{place}
                || ( ( $fields->{sigil} // '' ) eq '$' && blessed( $args{mem_in} ) );
            $nd->{stamp} = Chalk::MOP::Type->named('Scalar')
                if $location && _is_untyped($nd);
            # AN @ VARIABLE IS AN ARRAY, a % one a HASH, whatever inference
            # missed: `my @r;` arrives as a bare LexicalAccess stamped Unknown --
            # or Scalar, when a foreach walks it.
            # A SHARED one too: it is its module global's aggregate.
            if (( _is_untyped($nd) || $nd->{stamp}->is('Scalar') )
                    && ( !$fields->{shared} || ( $fields->{sigil} // '' ) =~ /\A[@%]\z/ )) {
                $nd->{stamp} = Chalk::MOP::Type->named('Array') if ( $fields->{sigil} // '' ) eq '@';
                $nd->{stamp} = Chalk::MOP::Type->named('Hash')  if ( $fields->{sigil} // '' ) eq '%';
            }
        }
        elsif ($op =~ /\A(?:Bit(?:And|Or|Xor)|Complement)\z/) {
            $args{flavor} = $fields->{flavor} if defined $fields->{flavor};
        }
        elsif ($op eq 'Ref') {
            # `\(@a)`: a reference to each element, not to the array.
            $args{each} = 1 if $fields->{each};
            $args{fresh_each_pass} = 1 if $fields->{fresh_each_pass};
            $args{lvalue} = $fields->{lvalue} if defined $fields->{lvalue};
            $args{anon} = 1 if $fields->{anon};
            # A REFERENCE TO A SCALAR VARIABLE is a ScalarRef, whatever
            # inference missed (`\$n` arrives Unknown).
            if (_is_untyped($nd)
                    && blessed($inputs[0]) && $inputs[0]->operation eq 'LexicalAccess') {
                my %by_sigil = ('$' => 'ScalarRef', '@' => 'ArrayRef', '%' => 'HashRef');
                $nd->{stamp} = Chalk::MOP::Type->named( $by_sigil{ $inputs[0]->sigil // '' } // 'Unknown' );
            }
            # A REFERENCE TO AN @ OR % VARIABLE is an ArrayRef or a HashRef,
            # WHATEVER THE WIRE SAYS: B::SoN stamps the variable by the value
            # of the op that reads it -- `!@a` reads @a as a count, so `my @a`
            # arrives Scalar (fixed above) and `\@a` ScalarRef (Earley.pm's
            # `\@held_rows`, tested by `!@held_rows`). (`\(@a)` is a
            # reference to each element: its stamp is not the array's.)
            if (!$fields->{each} && blessed($inputs[0]) && $inputs[0]->operation eq 'LexicalAccess'
                    && ( $inputs[0]->sigil // '' ) =~ /\A[@%]\z/) {
                $nd->{stamp} = Chalk::MOP::Type->named( $inputs[0]->sigil eq '@' ? 'ArrayRef' : 'HashRef' );
            }
        }
        elsif ($op eq 'Parameter') {
            # index is REQUIRED -- it is the node's identity. A missing one is a
            # producer/loader disagreement, not something to default away.
            $args{index} = $fields->{index};
            $args{name}  = $fields->{name};
            $args{sigil} = $fields->{sigil} // '$';
            $args{default_when} = $fields->{default_when} if defined $fields->{default_when};
        }
        elsif ($op eq 'FieldAccess' || $op eq 'FieldInit') {
            $args{field_index} = $fields->{field_index};
            $args{field_stash} = $fields->{field_stash};
        }
        elsif ($op eq 'NewObject') {
            $args{class_name} = $fields->{class_name};
        }
        elsif ($op eq 'CompoundAssign') {
            $args{op} = $fields->{op};
        }
        elsif ($op eq 'PostfixDeref') {
            $args{sigil} = $fields->{sigil};
            $args{copy}  = 1 if $fields->{copy};
            $args{soft}  = 1 if $fields->{soft};
            if (defined $fields->{line}) {
                @args{qw(eval_id file line)} = $fields->@{qw(eval_id file line)};
                $args{strict} = $fields->{strict} ? 1 : 0;
                $args{package} = $fields->{package} if defined $fields->{package};
            }
        }
        elsif ($op eq 'EntryDef') {
            $args{package} = $fields->{package} // '';
            $args{symbol}  = $fields->{symbol}  // '';
            # REQUIRED, not defaulted. `_` alone names three different things
            # ($_, @_, and the `-f _` filetest handle), so a wire without a
            # sigil does not identify a variable -- defaulting one here would
            # invent an identity and re-merge what the producer kept apart.
            die "GAP: EntryDef '" . ($fields->{symbol} // '?')
              . "' arrived with no sigil -- the wire predates sigil-qualified "
              . "stash identity, or the producer failed to stamp it."
                unless defined $fields->{sigil};
            $args{sigil}   = $fields->{sigil};
            $args{metaclass} = $fields->{metaclass} if defined $fields->{metaclass};
        }
        elsif ($op eq 'RegexMatch') {
            $args{pattern} = $fields->{pattern} // '';
            $args{flags}   = $fields->{flags}   // '';
            $args{code_bodies} = $fields->{code_bodies} if ref $fields->{code_bodies} eq 'ARRAY';
        }
        elsif ($op eq 'RegexSubst') {
            $args{pattern}     = $fields->{pattern}     // '';
            $args{replacement} = $fields->{replacement} // '';
            $args{flags}       = $fields->{flags}       // '';
            $args{replacement_body} = $fields->{replacement_body} if defined $fields->{replacement_body};
            $args{pattern_is_input} = $fields->{pattern_is_input} ? 1 : 0;
        }
        elsif ($op eq 'RegexCapture') {
            $args{n} = $fields->{n};
        }
        elsif ($op eq 'EnvRead') {
            $args{key} = $fields->{key};
        }
        elsif ($op eq 'SubDefined') {
            $args{$_} = $fields->{$_} for qw(name answer);
            $args{unless} = [ +($fields->{unless} // [])->@* ];
        }
        # B::SoN's ops the backend does not lower yet still LOAD, so it can say
        # by name what it lacks instead of the loader dying on the op.
        elsif ($op eq 'ReadOnly') {
            $args{if_false} = $fields->{if_false} ? 1 : 0;
        }
        elsif ($op =~ /\A(?:Exists|Delete|ElemRestore|Chomp|ChompValue)\z/) {
            $args{kind} = $fields->{kind} if defined $fields->{kind};
        }
        elsif ($op eq 'ScopeDrop') {
            $args{handed_on} = 1 if $fields->{handed_on};
        }
        elsif ($op eq 'Count') {
            $args{presence_test} = 1 if $fields->{presence_test};
        }
        elsif ($op eq 'EntryWrite') {
            $args{binds} = $fields->{binds} ? 1 : 0;
            $args{local} = $fields->{local} ? 1 : 0;
        }
        elsif ($op eq 'LocalAlias') {
            $args{name} = $fields->{name} if defined $fields->{name};
        }
        elsif ($op eq 'Lvalue') {
            $args{kind} = $fields->{kind} // '';
        }
        elsif ($op eq 'PackageMark') {
            $args{package} = $fields->{package};
        }
        elsif ($op eq 'Leave') {
            @args{qw(kind label)} = @$fields{qw(kind label)};
        }
        elsif ($op eq 'Match') {
            $args{flags} = $fields->{flags} if defined $fields->{flags};
            $args{code_bodies} = $fields->{code_bodies} if ref $fields->{code_bodies} eq 'ARRAY';
        }
        elsif ($op eq 'Transliterate') {
            $args{$_} = $fields->{$_} // '' for qw(from to flags);
        }
        elsif ($op eq 'VarDecl') {
            $args{scope} = $fields->{scope} // 'my';
        }
        elsif ($op eq 'Coerce') {
            # from_repr/to_repr are REPRESENTATIONS named in the producer's stamp
            # vocabulary. The two vocabularies now agree name-for-name, so these
            # pass straight through; the reconciliation that used to happen here
            # existed only for Boolean, which chalk spelled 'Bool'.
            $args{from_repr} = $fields->{from_repr};
            $args{to_repr}   = $fields->{to_repr};
        }

        $args{integer} = 1 if $fields->{integer};    # (one under `use integer`)
        # A PLACE: the storage an alias is bound to (aliases-as-places).
        if ( $fields->{place} ) {
            $args{place}  = true;
            $args{vivify} = true if $fields->{vivify};
            $args{fresh_each_pass} = 1 if $fields->{fresh_each_pass} && $op eq 'LexicalAccess';
        }
        my $node;
        if ($op eq 'Loop' && $phi_backedge_slot == 1) {
            push @loop_back_patches, [ scalar @nodes, $input_idx[1] ];
            $args{inputs} = [ $inputs[0] ];
        }
        if ($is_cfg) {
            $node = $factory->make_cfg($op, %args);
        }
        else {
            $node = $factory->make($op, %args);
            # TWO PINNED NODES OF ONE CONTENT are two nodes: `exists $_[$i] ?
            # $$alias : $_[$i]` read at two points of a foreach body. Interned
            # to one, the second pin overwrote the first, the arm's control
            # chain looped through its own If, and the loop body was dropped.
            $node = $factory->make_unique($op, %args)
                if defined $nd->{control_in} && blessed($node->control_in)
                && refaddr($node->control_in) != refaddr($nodes[ $nd->{control_in} ]);
            # (A MATCH FOR ITS CAPTURES AND ONE FOR ITS TRUTH, `(/(b)/, scalar(/(b)/))`)
            $node = $factory->make_unique($op, %args)
                if $op =~ /\A(?:RegexMatch|Match)\z/ && $node->stamp && $nd->{stamp} && $node->stamp->text ne $nd->{stamp}->text;
            # (A PINNED READ AND A PLAIN ONE of one content are two nodes too:
            # interned, a pinned memory version became the plain read -- no
            # version -- or the plain read was pinned where it is not made.)
            $node = $factory->make_unique($op, %args)
                if $placed{ refaddr($node) } && ( defined $nd->{control_in} || $nd->{mem_out} || $node->is_pinned || $node->is_memory_version );
        }

        # Produce-time control: decode a genuine control_in wire key, emitted
        # by to_wire for a graph built with control_in set directly (never
        # flattened into inputs[0]). Control-aware topo (_all_nodes_topo)
        # guarantees a node's control predecessor is always serialized
        # before it, so the referenced index is always already constructed
        # here.
        if (defined $nd->{control_in}) {
            $node->set_control_in($nodes[ $nd->{control_in} ]);
        }

        # Produce-time head/region: decode the genuine head wire key, emitted
        # by to_wire for a Region whose owning If/Loop was set at produce
        # time (set_region installs both If.region and Region.head). The
        # owning If/Loop is always a control predecessor of the Region, so
        # control-aware topo guarantees it is already constructed here --
        # no defer-patch needed, unlike the loop-Phi backedge.
        if ($op eq 'Region' && defined $nd->{head}) {
            $nodes[ $nd->{head} ]->set_region($node);
        }
        # A block eval's join names where its body begins: a control
        # predecessor, so already constructed.
        if ($op eq 'Region' && defined $nd->{fields} && defined $nd->{fields}{eval_entry}) {
            $node->set_eval_entry($nodes[ $nd->{fields}{eval_entry} ]
                // die "GAP: an eval's entry (node $nd->{fields}{eval_entry}) is not before its join\n");
        }
        $node->set_eval_want($nd->{fields}{eval_want})
            if $op eq 'Region' && defined $nd->{fields} && defined $nd->{fields}{eval_want};
        $node->set_eval_may_die(1)
            if $op eq 'Region' && defined $nd->{fields} && $nd->{fields}{eval_may_die};
        $node->set_catch(1) if $op eq 'Region' && defined $nd->{fields} && $nd->{fields}{catch};
        $node->set_kind($nd->{fields}{kind})
            if ($op eq 'Subscript' || $op eq 'Slice') && defined $nd->{fields} && defined $nd->{fields}{kind};
        $node->set_index_count($nd->{fields}{index_count})
            if $op eq 'Slice' && defined $nd->{fields} && defined $nd->{fields}{index_count};
        $node->set_vivify(1) if $op eq 'Slice' && defined $nd->{fields} && $nd->{fields}{vivify};
        # A key read of %main::: whether the key was there at compile time.
        $node->set_stash_has($nd->{fields}{stash_has})
            if ($op eq 'Subscript' || $op eq 'Exists') && defined $nd->{fields} && defined $nd->{fields}{stash_has};
        # A division's that may die: its eval and its site.
        $node->set_die_site($nd->{fields}{eval_id}, $nd->{fields}{file}, $nd->{fields}{line})
            if ( $op eq 'Divide' || $op eq 'Modulo' ) && defined $nd->{fields} && defined $nd->{fields}{line};
        # A die's site: the file and line perl's message names.
        # (a method call's too: where no class answers it, perl's message names it)
        $node->set_site($nd->{fields}{file}, $nd->{fields}{line}, ( $op eq 'Call' ? $nd->{fields}{package} : () ))
            if ( $op eq 'Unwind' || $op eq 'Call' || $op eq 'Ref' ) && defined $nd->{fields} && defined $nd->{fields}{line};
        $node->set_xs(1) if $op eq 'Call' && $nd->{fields} && $nd->{fields}{xs};
        # A rethrow: the end of a way out with no eval (design B1).
        $node->set_rethrow(1) if $op eq 'Unwind' && $nd->{fields} && $nd->{fields}{rethrow};
        # A leave (`last LABEL` ending the sub): no die, a return to its caller.
        $node->set_leave( $nd->{fields}{leave}, $nd->{fields}{label} )
            if $op eq 'Unwind' && $nd->{fields} && defined $nd->{fields}{leave};
        # A block eval's id, on its join and on each die it lexically holds.
        $node->set_eval_id($nd->{fields}{eval_id})
            if ($op eq 'Region' || $op eq 'Unwind' || $op eq 'Call') && defined $nd->{fields}
            && defined $nd->{fields}{eval_id};

        # Map a B::SoN stamp to a Chalk representation so the backend can lower
        # the node runtime-free. Chalk's own serializer emits no stamp, so this
        # only fires for B::SoN-produced JSON.
        # AN Exc's VALUE is the exception in flight: a scalar (what a die threw).
        $nd->{stamp} //= Chalk::MOP::Type->named('Scalar') if $op eq 'Exc';
        # (every type of the lattice, Unknown too: "inference ran and could not
        # say" is not "no type yet")
        $node->set_stamp( $nd->{stamp} ) if defined $nd->{stamp};

        # A BUILTIN CALL STAMPED `List` YIELDS AN AGGREGATE, and its consumers
        # need a representation before lowering -- _require_repr runs as a
        # pre-pass, so `Count(keys %h)` died on an operand with none.
        #
        # This must happen HERE and cannot happen in Analysis: `stamp` and
        # `representation` are ONE field: $nd->{stamp} is the last place the
        # wire's answer exists.
        #
        # `Array`, not `List`. List is the right TYPE and an invalid
        # REPRESENTATION -- arity-polymorphic, refused by name in
        # %_REPR_NO_MACHINE_TYPE -- and what enters this field must be an
        # encoding. The encoding of a materialised list of scalars is %Array*.
        #
        # Keyed on the stamp the producer computed from the CALLSITE'S OWN
        # CONTEXT (want=3 gives List, want=2 gives Int), not on a builtin-name
        # table here: `keys` is a count in scalar context and the keys in list
        # context, so a name table would be vaguer than the op. TypeLibrary
        # has no `keys` row for exactly that reason.
        # THE ARGUMENT IS ABOUT THE VALUE, NOT THE OP that produced it, so the
        # rescue covers an ArrayLiteral too. `my @g = grep { ... } (3,1,2)`
        # stamps its SOURCE LIST `List` on the wire; the drop above then left
        # it with no representation and the backend refused at
        # "Length.operand ... with NO representation (undef)" -- a message that
        # names TypeInference and sends the reader to the wrong layer, because
        # nothing had failed to infer. The answer was on the wire and this
        # filter discarded it.
        #
        # Scoped to the ops that MATERIALISE a list of scalars -- a builtin
        # Call and a literal. It is deliberately NOT every List-stamped node:
        # the drop exists because `List` is arity-polymorphic and most things
        # wearing it have no single encoding, and re-stamping all of them
        # `Array` would be exactly the guess the drop prevents.
        if ($node->stamp_is('List')
                && ( $op eq 'ArrayLiteral'
                  || ($op eq 'Call'
                      && ($fields->{dispatch_kind} // '') eq 'builtin') )) {
            $node->set_stamp( Chalk::MOP::Type->named('Array') );
        }

        # A Print carries no stamp (the producer leaves it unstamped), but perl's
        # print returns a genuine boolean (builtin::is_bool true), so a
        # value-context `my $ok = print ...` reads Bool:1. Seed the repr as Boolean
        # so the return epilogue tags it correctly. A Maybe[Boolean] from the wire
        # is kept: it is the honest type (a failed print returns undef).
        # shortcut: a wire `Scalar` is still overridden; it goes when B::SoN
        # stamps Print Maybe[Boolean] (stage 1 of Maybe[T], t1-shape-from-t2.md).
        if ($op eq 'Print') {
            $node->set_stamp( Chalk::MOP::Type->named('Boolean') ) unless $node->stamp_is('Maybe[Boolean]');
            $node->set_has_filehandle(1) if $fields->{has_filehandle};
        }

        $placed{ refaddr($node) } = 1;
        push @nodes, $node;
    }

    # A READ OF A CAPTURED VARIABLE (CellRead) is typed by its use, as
    # B::SoN types a read of an address-taken `my` (`$k * 2` reads $k as
    # Num): a number where only numeric operators read it, a string where
    # only string ones do, else its Slot, read by its tag. Left Unknown, a
    # closure's `$_[0] * $k` reached the backend as arithmetic over nothing.
    {
        state %num = map { $_ => 1 } qw(Add Subtract Multiply Divide Modulo Power NumEq NumNe NumLt NumLe NumGt NumGe NumCmp Negate);
        state %str = map { $_ => 1 } qw(Concat StrEq StrNe StrLt StrLe StrGt StrGe StrCmp);
        for my $n (grep { $_->operation eq 'CellRead' && $_->is_untyped } @nodes) {
            my %uses = map { $num{ $_->operation } ? ( Num => 1 ) : $str{ $_->operation } ? ( Str => 1 ) : ( Scalar => 1 ) }
                grep { blessed($_) && grep { blessed($_) && refaddr($_) == refaddr($n) } $_->inputs->@* }
                ( $n->consumers // [] )->@*;
            my @k = keys %uses;
            $n->set_stamp( Chalk::MOP::Type->named( @k == 1 ? $k[0] : 'Scalar' ) );
        }
    }

    # Wire the deferred loop-Phi backedges now that every node exists.
    for my $patch (@backedge_patches) {
        my ($phi_idx, $val_idx) = @$patch;
        $nodes[$phi_idx]->set_backedge($nodes[$val_idx]);
    }
    # (and the Loops' back inputs: the control each pass ends at)
    $nodes[ $_->[0] ]->set_backedge_ctrl( $nodes[ $_->[1] ] ) for @loop_back_patches;

    my $start   = $nodes[ $method_data->{start} ];
    my @returns = map { $nodes[$_] } $method_data->{returns}->@*;

    my $graph = Chalk::IR::Graph->new(start => $start, returns => \@returns);

    # A statement-effect node reachable ONLY through a Return's control_in chain
    # (a field store in an ADJUST body, whose result value is not the Return
    # value) is not seeded by start/returns and would be dropped from the graph's
    # membership. Merge each Return's control_in chain so those stores count as
    # body statements (the ADJUST emitter reads graph->members).
    for my $r (@returns) {
        my $c = $r->can('control_in') ? $r->control_in : undef;
        my %seen;
        while (defined $c && blessed($c) && !$seen{ $c->id }++) {
            $graph->merge($c);
            $c = $c->can('control_in') ? $c->control_in : undef;
        }
    }

    return $graph;
}





# _name_next_methods(\%methods) -- `$self->next::method` in P::m is P::next::method::m, as B::SoN writes P::SUPER::m.
sub _name_next_methods ($methods) {
    for my $in ( sort keys %$methods ) {
        my $of = $in =~ s/::__ANON__:.*//sr;
        my ( $package, $sub ) = $of =~ /\A(.+)::([^:]+)\z/ or next;
        for my $n ( _wire_nodes( $methods->{$in} ) ) {
            my $f = $n->{fields} // next;
            $f->{name} = "${package}::next::method::$sub" if ( $n->{op} // '' ) eq 'Call' && ( $f->{name} // '' ) eq 'next::method';
        }
    }
    return;
}
# THE GRAPHS THE PROGRAM MAY RUN (_reachable_methods), all the wire carried, the module subs B::SoN
# refused, and those of them a graph that runs calls -- for the passes that ask
# which code runs (Analysis::_answer_sub_defined).
our ( %RUN, %ON_WIRE, %REFUSED, %REFUSED_CALLED, %CALLED );   # %CALLED: names a running graph calls (full, or a method's short name)
# The pragmas a require of runs no code a program sees: a require of one is
# no load of code the program would not have.
our %PURE_PRAGMA = map { $_ => 1 } qw(strict.pm warnings.pm utf8.pm feature.pm);

# _reachable_methods(\%methods) -> the names of the graphs the program may run.
# load loads only these: what is never run is neither compiled nor read.
# Dies when one runs a module sub B::SoN refused (`refused`), in its words.
# Its own graphs all may; a followed module's sub (marked `module` on the wire)
# only once a graph that may run calls it -- by its name, or (a method call,
# dispatched at run time) by its sub name -- or it is a body lifted from one.
# POSIX's AUTOLOAD makes names symbolically; a program that never calls it
# does not change its stash by loading POSIX, nor need it compiled.
# shortcut: a call by a computed name (&{"POSIX::$f"}) does not reach a module
# sub; such a call is refused elsewhere, and reaching would need its names.
sub _reachable_methods ($methods, $classes = {}, $refused = {}) {
    %REFUSED_CALLED = ();
    %CALLED = ();
    # SURE: the program's own graphs, and what a sure graph calls by name, by a
    # named class's method, or lifts. A method call on an unknown invocant only
    # MAY reach a sub of its name: loaded, but never reason to refuse.
    my %sure = map { $_ => 1 } grep { !defined $methods->{$_}{module} } keys $methods->%*;
    my %seen = %sure;
    my @work = keys %seen;
    my ( %by_sub, %lifted );   # %lifted: a graph's name => those of the bodies lifted from it
    for my $name (keys %$methods) {
        my $from = $name;
        push $lifted{$from}->@*, $name while $from =~ s/\A(.+)::__(?:ANON|SORTCMP|SUBSTREPL)__:.*\z/$1/s;
        my ($sub) = $name =~ /::(\w+)\z/ or next;
        push $by_sub{$sub}->@*, $name;
    }
    # %above: a class => [ it and the classes above it ], depth first; %below: a class => the classes under it.
    my ( %above, %below );
    for my $class ( sort keys %$classes ) {
        my ( @next, %up ) = ($class);
        while ( defined( my $c = shift @next ) ) {
            next if $up{$c}++;
            push $above{$class}->@*, $c;
            push $below{$c}->@*, $class if $c ne $class;
            my $parents = ( $classes->{$c} // {} )->{parents} // [];
            @next = ( $parents->@*, @next );
        }
    }
    # A CALL OF A METHOD NAMED BY A VALUE (`$self->$how(...)`) may run any sub
    # whose name a string in running code spells: loaded once there is one.
    my ( $by_value, %spelled );
    while (defined( my $g = shift @work )) {
        my ( @sure, @maybe );
        my %by_id = map { ( $_->{id} // '' ) => $_ } _wire_nodes( $methods->{$g} );
        for my $n ( _wire_nodes( $methods->{$g} ) ) {
            # A REFERENCE TO A NAMED SUB (`\&M::f`) may be called through: it
            # runs as surely as a call by its name (a refused one refuses).
            if ( ( $n->{op} // '' ) eq 'Constant' && ( $n->{fields}{const_type} // '' ) eq 'code' && defined( my $q = $n->{fields}{value} ) ) {
                die "GAP: $q, which the program takes a reference to, is refused in its module: $refused->{$q}\n"
                    if $sure{$g} && defined $refused->{$q};
                push @sure, $q;
                next;
            }
            $spelled{ $n->{fields}{value} } = 1
                if ( $n->{op} // '' ) eq 'Constant' && ( $n->{fields}{const_type} // '' ) eq 'string' && $by_sub{ $n->{fields}{value} // '' };
            next unless ( $n->{op} // '' ) eq 'Call';
            my $f    = $n->{fields} // {};
            $by_value = 1 if ( $f->{dispatch_kind} // '' ) eq 'dynamic_method';
            my $name = $f->{name} // next;
            # A METHOD CALL ON A NAMED CLASS dispatches through that class's
            # chain; the first sub of the name there is the one it runs.
            my $hit;
            if ( ( $f->{dispatch_kind} // '' ) eq 'method' && defined( my $c = $f->{class_name} ) ) {
                my $above = $above{$c} // [$c];
                my @has   = grep { $methods->{$_} || $refused->{$_} } map { "${_}::$name" } $above->@*;
                # (past several parents, another than the first may be first in the order that the class asks for)
                ( $hit, my @later ) = @has;
                push @maybe, @later;
            }
            # ON AN OBJECT (`$self->$name`), of that class or one under it: an
            # override of one under it may run. (On a class written out, not.)
            push @maybe, map { "${_}::$name" } ( $below{ $f->{class_name} } // [] )->@*
                if defined $hit && ( ( $by_id{ ( $n->{inputs} // [] )->[0] // '' } // {} )->{op} // '' ) ne 'Constant';
            my $runs = $hit // ( ( $f->{dispatch_kind} // '' ) eq 'direct' ? $name : undef );
            # A REFUSED MODULE SUB a sure graph runs (wire `refused`): the
            # program cannot be compiled without it -- say why, in its words.
            die "GAP: $runs, which the program calls, is refused in its module: $refused->{$runs}\n"
                if $sure{$g} && defined $runs && defined $refused->{$runs};
            # A METHOD CALL OF NO CLASS KNOWN HERE may run a refused sub of its
            # name in one of the program's own packages (not a followed
            # module's): perl would run it, so say why it cannot be compiled.
            if ( $sure{$g} && !defined $runs && ( $f->{dispatch_kind} // '' ) eq 'method' ) {
                my $short = $name =~ s/\A.*:://r;
                my ($own) = $g =~ /\A(.*)::/;
                for my $r ( sort grep { /::\Q$short\E\z/ } keys $refused->%* ) {
                    my ($pkg) = $r =~ /\A(.*)::/;
                    # (or the calling sub's own package: `$class->_free` in a
                    # module's class method runs that module's _free)
                    die "GAP: a method call that may run $r, which is refused in its module: $refused->{$r}\n"
                        if $pkg eq ( $own // '' )
                        || grep { /\A\Q$pkg\E::\w+\z/ && !defined $methods->{$_}{module} } keys $methods->%*;
                }
            }
            $CALLED{ $runs // $name } = 1;
            if ( defined $runs ) { push @sure, $runs }
            else { push @maybe, $name, +($by_sub{ $name =~ s/\A.*:://r } // [])->@* }
            # UNIVERSAL::can BY A NAME KNOWN HERE: the sub it names may be
            # handed back and run, so it is loaded. (A name not known here
            # reaches none: an unreached sub stays in its stash by name.)
            if ( ( $f->{dispatch_kind} // '' ) eq 'method' && $name eq 'can' && !defined $hit ) {
                my $arg = $by_id{ ( $n->{inputs} // [] )->[1] // '' } // {};
                push @maybe, +($by_sub{ $arg->{fields}{value} } // [])->@*
                    if ( $arg->{op} // '' ) eq 'Constant' && defined $arg->{fields}{value};
            }
        }
        push @maybe, map { $by_sub{$_}->@* } keys %spelled if $by_value;
        push @sure, ( $lifted{$g} // [] )->@*;
        $REFUSED_CALLED{$_} = 1 for grep { $refused->{$_} } @sure, @maybe;
        for my $k (@sure, @maybe) {
            next unless $methods->{$k};
            my $up = $sure{$g} && !$sure{$k} && grep { $_ eq $k } @sure;
            $sure{$k} = 1 if $up;
            next if $seen{$k} && !$up;
            $seen{$k} = 1;
            push @work, $k;
        }
    }
    return keys %seen;
}

# load($wire) — inflate a wire into named Chalk::IR::Graph instances.
# -----------------------------------------------------------------------
# _stash_changes($data) -> what in the program may change %main:: while it
# runs (a reason), or undef. A key read of the stash is lowered from what
# B::SoN saw when the program compiled (stash_has) only where nothing may:
# a store to or delete from the stash, a symbolic dereference (it makes
# the name it reads), a string eval, a do FILE, a require of a module not
# already loaded, an import the program does not define.
sub _stash_changes ($data) {
    my %methods = ( $data->{methods} // {} )->%*;
    for my $m (values %methods) {
        my %by = map { ( $_->{id} // '' ) => $_ } ( $m->{nodes} // [] )->@*;
        for my $n (values %by) {
            my $op = $n->{op} // '';
            my $f  = $n->{fields} // {};
            my @in = map { defined $_ ? $by{$_} // {} : {} } ( $n->{inputs} // [] )->@*;
            my $to_stash = sub ($x) {
                my $i = $x->{op} // '';
                ( $x = $by{ ( $x->{inputs} // [] )->[0] // '' } // {} ), $i = $x->{op} // ''
                    if $i eq 'Subscript';
                return $i eq 'EntryDef' && ( ( $x->{fields} // {} )->{symbol} // '' ) =~ /::\z/;
            };
            return 'a store to or delete from the stash'
                if $op =~ /\A(?:Delete|EntryWrite|Assign|ListAssign|CompoundAssign|ElemRestore|LocalAlias)\z/
                && @in && $to_stash->($in[0]);
            return 'a symbolic dereference'
                if $op eq 'PostfixDeref' && ( $f->{sigil} // '' ) ne '*' && ( ( $in[0] // {} )->{stamp} ? $in[0]{stamp}->name : '' ) !~ /Ref\z|\ACode/;
            return 'a string eval' if $op eq 'Coerce' && ( $f->{to_repr} // '' ) eq 'Code';
            next unless $op eq 'Call';
            my $name = $f->{name} // '';
            return 'a do FILE' if $name eq 'dofile';
            if ($name eq 'require') {
                my $k = ( ( $in[0] // {} )->{op} // '' ) eq 'Constant' ? $in[0]{fields}{value} : undef;
                return 'a require of what is not known to be loaded' unless defined $k;
                ( my $mod = $k ) =~ s/\.pm\z//;
                $mod =~ s{/}{::}g;
                $k = join('/', split /::/, $k) . '.pm' unless $k =~ /\.pm\z/;
                return 'a require of what is not known to be loaded'
                    unless $PURE_PRAGMA{$k} || $Chalk::IR::Loader::USED_MODULES{$mod};
            }
            return 'an import the program does not define'
                if $name =~ /\A(?:import|unimport)\z/ && ( $f->{dispatch_kind} // '' ) ne 'builtin'
                && !$methods{ ( $f->{class_name} // '' ) . "::$name" };
        }
    }
    return undef;
}

# _returned_unknown_calls($method_data) -> the ids of the direct calls with no
# context of their own whose value a Return returns, directly or through a
# Phi: `return g()` is made in its caller's context.
sub _returned_unknown_calls ($m) {
    my %by = map { ( $_->{id} => $_ ) } _wire_nodes($m);
    my (@out, %seen);
    my @q = map { ( $_->{inputs} // [] )->[0] // () }
            grep { ( $_->{op} // '' ) eq 'Return' } values %by;
    while (defined(my $id = shift @q)) {
        next if $seen{$id}++;
        my $n = $by{$id} or next;
        my $f = $n->{fields} // {};
        if (( $n->{op} // '' ) eq 'Phi') { push @q, ( $n->{inputs} // [] )->@*; next }
        push @out, $id
            if ( $n->{op} // '' ) eq 'Call' && ( $f->{dispatch_kind} // '' ) eq 'direct'
            && !defined $f->{want};
    }
    return @out;
}

# _returned_context_free_calls($graph) -> the direct calls with no context of
# their own that its Returns return, directly or through a Phi.
sub _returned_context_free_calls ($g) {
    my (@out, %seen);
    my @q = map { $_->inputs->[0] // () } grep { blessed($_) } ( $g->returns // [] )->@*;
    while (defined(my $n = shift @q)) {
        next unless blessed($n) && !$seen{ refaddr($n) }++;
        if ($n->operation eq 'Phi') { push @q, $n->inputs->@*; next }
        push @out, $n
            if $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'direct'
            # (`caller`: the copy's context is its caller's, handed on -- trd1138)
            && $n->can('want') && ( $n->want // 'caller' ) eq 'caller';
    }
    return @out;
}

# _phis_to_return($graph, $node) -> the Phis between $node and a Return.
sub _phis_to_return ($g, $node) {
    my (@out, %seen);
    my @q = map { $_->inputs->[0] // () } grep { blessed($_) } ( $g->returns // [] )->@*;
    my %path;
    my $walk; $walk = sub ($n) {
        return 0 unless blessed($n);
        return 1 if refaddr($n) == refaddr($node);
        return 0 unless $n->operation eq 'Phi' && !$seen{ refaddr($n) }++;
        my $on = 0;
        $on |= $walk->($_) for $n->inputs->@*;
        push @out, $n if $on;
        return $on;
    };
    $walk->($_) for @q;
    return @out;
}

# _wire_nodes($method_data) -> its wire nodes, whether listed or keyed by id.
sub _wire_nodes ($m) {
    my $ns = $m->{nodes} // [];
    return ref $ns eq 'HASH' ? values %$ns : @$ns;
}

sub untyped ($class, $wire) {
    # THE WIRE IS SEREAL (-MO=SoN,sereal): its magic says so, and Chalk's own
    # decoder reads it. JSON is not read: chalk lib loads no outside module.
    # A WIRE ALREADY DECODED (a hash: a caller that decoded it) is taken as it is.
    my $data    = ref $wire eq 'HASH' ? $wire
                : substr( $wire, 0, 4 ) eq "=\xF3rl" ? Chalk::Sereal::Decoder->new->decode($wire)
                : die "GAP: not a wire chalk reads (B::SoN's Sereal wire, or one already decoded)\n";
    # ONE READER, OF WIRE V2 (docs/plans/2026-11-20-wire-v2.md). Wire v1 is
    # gone (stage 6): B::SoN writes v2 only, and a v1 wire, or one that does
    # not say, is refused by name -- its memory was a positional input no
    # reader here takes for one. `profile`, the parts of v2 a wire obeyed
    # while the migration ran, is gone too (stage 10): every part is v2, and a
    # wire that lists them was written before -- refused by name, not let off
    # a part it leaves out.
    my $version = $data->{version} // 'none';
    die "GAP: wire version $version is not one chalk reads (wire v2 only)\n" unless $version eq '2';
    die 'GAP: wire v2 `profile` ' . ( ref $data->{profile} eq 'ARRAY' ? '[' . join( ' ', $data->{profile}->@* ) . ']' : $data->{profile} // 'null' )
        . ": a wire from before wire v2 closed (stage 10); every part is v2 now\n" if exists $data->{profile};
    for my $n ( map { _wire_nodes($_) } values( ( $data->{methods} // {} )->%* ), ( $data->{phase_blocks} // [] )->@* ) {
        die "GAP: a wire whose types are names ('$n->{stamp}'), from before a type was an object\n" if defined $n->{stamp} && !ref $n->{stamp};
    }
    # WHAT RAN BEFORE THE MAIN LINE AND IS NOT ON THE WIRE -- an INIT or
    # CHECK block, a followed module's file-level code beyond plain package
    # data -- B::SoN names (`start_up`, third final audit, N9): the program
    # would run from a guess at its start state. Refused in its words.
    die( ( $data->{start_up} =~ s/\n?\z/\n/r ) ) if defined $data->{start_up};
    # EVERY WIRE is held to the memory invariant (L1-L11), each of its graphs,
    # before any is made -- but one chalk wrote itself (to_wire's, its tests'
    # round trip: `writer: chalk`) whose graphs are PROVABLY MEMORY-FREE: no
    # memory edge, no MemStart or memory Phi, and no node of a kind that reads
    # or writes memory (_memory_free). Such a graph threads no memory (a
    # Return names none), and there is none to break. `writer: chalk` alone
    # let any wire off (third final audit, risk 10); it was keyed on `dowarn`
    # before, and a wire that left that out was let off both checks (final
    # audit 2026-11-24, clause 4).
    my $theirs = ( $data->{writer} // '' ) ne 'chalk'
        || grep { !_memory_free($_) } values( ( $data->{methods} // {} )->%* ), ( $data->{phase_blocks} // [] )->@*;
    if ($theirs) {
        my $inv = Chalk::IR::Loader::WireInvariant->new;
        $inv->check( $_, $data->{methods}{$_} ) for sort keys +( $data->{methods} // {} )->%*;
        $inv->check( 'a ' . ( $_->{phase} // 'phase' ) . ' block', $_ ) for ( $data->{phase_blocks} // [] )->@*;
        # (L11, across the graphs: an alias carried as a value is private)
        Chalk::IR::Loader::WireAliases->new->check( $data->{methods} );
    }
    # The text after __DATA__ / __END__, which DATA reads (absent: none).
    our $DATA_SECTION = $data->{data_section};

    # A BEGIN OR END BLOCK WITH EFFECTS OF ITS OWN is refused, not dropped:
    # only `methods` is loaded, so a program's `BEGIN { print }` and `END {
    # print }` vanished and it printed its main line alone. A `use` is a
    # BEGIN block too, and compile-time: ONE `require` of a module's file (or of a
    # perl version) and
    # import, unimport or VERSION calls on that module (`no` unimports, `use
    # X 1.0` checks a VERSION). Only that shape is let through -- the bare
    # names were, and a program's own `BEGIN { Foo->import }` and a `require`
    # of a file by path were dropped with whatever they printed.
    # The modules a `use` names -- parent and base set up inheritance there.
    our %USED_MODULES = ();
    # The perl versions a `use VERSION` names (5.036): v5.35 and later turn
    # warnings on.
    our %USED_VERSIONS = ();
    # The packages that ask for C3 (`use mro 'c3'` in them).
    our %C3 = ();
    # PERL'S WARNING SWITCHES for the run, B::SoN's `dowarn`: { on => -w or
    # $^W, all_on => -W, all_off => -X }, each true or false; undef where the
    # wire does not say (a B::SoN before 2026-11-15).
    our $DOWARN = ref $data->{dowarn} eq 'HASH'
        ? { map { ( $_ => ( $data->{dowarn}{$_} ? 1 : 0 ) ) } qw(on all_on all_off) }
        : undef;
    # BEGIN and END blocks with effects: loaded as graphs of their
    # own, [phase, name] in source order; the program lowering runs a BEGIN
    # before its main line and an END after it (pvm 258).
    our @PHASE_BLOCKS = ();
    our @PHASE_GRAPHS = ();
    our %CODE_GRAPHS = ();
    # THE MODULES AND FILES B::SoN FOLLOWED (a sub's `module`: Foo::Bar, or a
    # required .pl by its path): compiled in, so a require of one is done.
    our %FOLLOWED = map { ( $_->{module} => 1 ) } grep { ref $_ eq 'HASH' && defined $_->{module} }
        values +($data->{methods} // {})->%*;
    my $phase_n = 0;
    # Each sub's prototype, by its full name: prototype(\&f) reads it. A sub
    # the program defines with none is there, undef.
    our %PROTOTYPES = ();
    if (ref $data->{classes} eq 'HASH') {
        for my $pkg (keys $data->{classes}->%*) {
            my $subs = $data->{classes}{$pkg}{subs};
            next unless ref $subs eq 'HASH';
            $PROTOTYPES{"${pkg}::$_"} = ref $subs->{$_} eq 'HASH' ? $subs->{$_}{prototype} : undef
                for keys %$subs;
        }
    }
    for my $p (($data->{phase_blocks} // [])->@*) {
        my @nodes = ($p->{nodes} // [])->@*;
        my %by_id = map { ( $_->{id} // '' ) => $_ } @nodes;
        my @calls = grep { ( $_->{op} // '' ) eq 'Call' } @nodes;
        my @req   = grep { ( ( $_->{fields} // {} )->{name} // '' ) eq 'require' } @calls;
        my $file  = @req == 1
            ? ( ( $by_id{ ( $req[0]{inputs} // [] )->[0] // '' } // {} )->{fields} // {} )->{value}
            : undef;
        my $module = defined $file && $file =~ m{\A(\w+(?:/\w+)*)\.pm\z}
            ? $1 =~ s{/}{::}gr : undef;
        # `use v5.42` requires a perl version: a number, and nothing else.
        my $is_version = @calls == 1 && @req == 1 && defined $file
            && $file =~ /\A\d+(?:\.\d+)*\z/;
        # (a VERSION of the program's own is code that runs there, as any other in a BEGIN block)
        my $own_version = grep { /::VERSION\z/ } keys +( $data->{methods} // {} )->%*;
        my $is_use = $is_version || defined $module && !grep {
            my $f = $_->{fields} // {};
            ( $f->{name} // '' ) eq 'VERSION' && $own_version ||
            ( $f->{name} // '' ) ne 'require'
                && !( ( $f->{name} // '' ) =~ /\A(?:import|unimport|VERSION)\z/
                      && ( $f->{class_name} // '' ) eq $module )
        } @calls;
        my @effects = grep {
            # (a Copy or a ReadOnly of a constant is a value: `use parent
            # -norequire, ...` hands on a folded `-norequire`, a Copy)
            ( $_->{op} // '' ) !~ /\A(?:Start|Constant|Copy|ReadOnly|MemStart|Return)\z/
                && !( $is_use && ( $_->{op} // '' ) eq 'Call' )
        } @nodes;
        if (@effects && ( $p->{phase} // '' ) =~ /\A(?:BEGIN|END)\z/ && !$is_use) {
            my $name = ( $p->{package} // 'main' ) . "::__$p->{phase}_" . $phase_n++;
            $data->{methods}{$name} = { map { $_ => $p->{$_} } qw(nodes start returns) };
            push @PHASE_BLOCKS, [ $p->{phase}, $name ];
            next;
        }
        die "GAP: a $p->{phase} block with effects of its own is not lowered "
          . "(a BEGIN or END block runs outside the main program)\n" if @effects;
        $USED_MODULES{$module} = 1 if $is_use && defined $module;
        if ( $is_use && ( $module // '' ) eq 'mro' ) {
            my ($how) = grep { ( $_ // '' ) =~ /\A(?:c3|dfs)\z/ } map { ( $_->{fields} // {} )->{value} } @nodes;
            $C3{ $p->{package} // 'main' } = $how eq 'c3' if defined $how;
        }
        $USED_VERSIONS{$file} = 1 if $is_version;
    }
    # A FOLLOWED MODULE'S SUB the program never reaches is not loaded.
    _name_next_methods( $data->{methods} // {} );
    my %run = map { $_ => 1 } _reachable_methods( $data->{methods} // {}, $data->{classes} // {}, $data->{refused} // {} );
    my @gone = grep { !$run{$_} } keys +($data->{methods} // {})->%*;
    # (what runs, for the passes that ask: Analysis::_answer_sub_defined)
    %RUN = %run;
    %ON_WIRE = map { ( $_ => 1 ) } keys +($data->{methods} // {})->%*;
    %REFUSED = +($data->{refused} // {})->%*;
    # WHAT THE WIRE GIVES NO ORDER OR MEMORY VERSION FOR IS REFUSED HERE, by
    # name, before a graph is made: the loader drops what control does not
    # reach, so nothing after this can see a store B::SoN left floating.
    my %defined = map { ( $_ => $data->{methods}{$_} ) } grep { !defined $data->{methods}{$_}{module} } keys %ON_WIRE;
    delete $data->{methods}->@{@gone};
    # (NOT A WIRE CHALK WROTE ITSELF, to_wire's: its nodes are not placed by
    # B::SoN's rules. Every other is checked -- `dowarn` or none.)
    Chalk::IR::Loader::WireCheck->new( methods => $data->{methods}, defined => \%defined )->check
        if $theirs;
    # (L12-L14, what a node reads -- a record binds `my` variables, a read of
    # changeable state names a version, an effect is on the chain -- on the
    # graphs the program may run: a followed module's sub it never reaches,
    # List::Util::_Pair::key's, is not lowered, whatever it reads)
    if ($theirs) {
        my $reads = Chalk::IR::Loader::WireReads->new;
        $reads->check( $_, $data->{methods}{$_} ) for sort keys $data->{methods}->%*;
    }
    # ...and its class's record of it: a module's class keeps its shape, and
    # the name stays in its stash, unloaded (can() asks by name).
    # (and a sub B::SoN refused that no running graph may call: never run,
    # only asked of by can() -- not lowered)
    my %gone = map { $_ => 1 } @gone, grep { !$REFUSED_CALLED{$_} } keys %REFUSED;
    for my $cd ( values +($data->{classes} // {})->%* ) {
        for my $kind (qw(subs methods)) {
            my $h = $cd->{$kind} or next;
            my @out = grep { $gone{ ref $h->{$_} eq 'HASH' ? $h->{$_}{graph} // '' : $h->{$_} // '' } } keys %$h;
            push $cd->{unloaded}->@*, @out;
            delete @$h{@out};
        }
    }
    our $STASH_CHANGES = _stash_changes($data);

    my %graphs;
    for my $name (sort keys $data->{methods}->%*) {
        $graphs{$name} = _deserialize_graph($data->{methods}{$name});
    }

    # CONTEXT IS A TYPE PARAMETER (perigrin, 2026-10-31): a sub whose value
    # depends on its caller's context gets a copy of its own for each context
    # a call makes it in -- its wire graph deserialized again, so nodes,
    # regions and memory chains are its own. A call targets its context's
    # copy (Analysis::_attach_call_targets). Depending on the caller's
    # context: a node the producer marks `runtime` (an eval), or a returned
    # call with no context of its own (`return g()`, whose context is f's
    # caller's, so f's Return has no scalar face).
    our %CONTEXT_COPY = ();
    # The copies made for a caller's-context eval, whose list-context value
    # is the eval's list (Analysis types such a call List).
    our %CONTEXT_COPY_EVAL = ();
    my %called_in;
    for my $m (values $data->{methods}->%*) {
        for my $n (_wire_nodes($m)) {
            my $f = $n->{fields} // {};
            $called_in{ $f->{name} }{ $f->{want} } = 1
                if ( $n->{op} // '' ) eq 'Call' && ( $f->{dispatch_kind} // '' ) eq 'direct'
                && ( $f->{want} // '' ) =~ /\A(?:list|scalar)\z/ && defined $f->{name};
        }
    }
    for my $name (sort keys %called_in) {
        my $m = $data->{methods}{$name} or next;
        my @returned = _returned_unknown_calls($m);
        my $returned = scalar @returned;
        # A list copy for a returned call only where its callee returns no
        # context-free call itself: a chain (ev/od, calling each other) is
        # left as it is.
        my %by = map { ( $_->{id} => $_ ) } _wire_nodes($m);
        my $chain = grep {
            my $callee = $data->{methods}{ ( $by{$_}{fields} // {} )->{name} // '' };
            $callee && _returned_unknown_calls($callee)
        } @returned;
        my $runtime  = grep {
            my $f = $_->{fields} // {};
            ( $f->{want} // '' ) eq 'runtime' || ( $f->{eval_want} // '' ) eq 'runtime'
        } _wire_nodes($m);
        for my $ctx (sort keys $called_in{$name}->%*) {
            next unless $runtime || ( $returned && ( $ctx eq 'scalar' || !$chain ) );
            my $key = "$name\@$ctx";
            $graphs{$key} = _deserialize_graph($m);
            $CONTEXT_COPY{$name}{$ctx} = $key;
            $CONTEXT_COPY_EVAL{$key} = 1 if $runtime;
            # Its caller's-context eval is an eval in this context.
            $_->set_eval_want($ctx) for grep {
                $_->operation eq 'Region' && ( $_->eval_want // '' ) eq 'runtime'
            } Chalk::IR::Analysis::Calls::_all_graph_nodes($graphs{$key});
            # Its returned call is made in this context, typed afresh by
            # Analysis from its callee's reading for it -- as are the Phis it
            # reaches the Return through (the producer typed both a list).
            for my $c (_returned_context_free_calls($graphs{$key})) {
                $c->set_want($ctx);
                next unless $ctx eq 'scalar';
                $c->set_stamp(undef);
                $_->set_stamp(undef) for grep { $_->operation eq 'Phi' }
                    _phis_to_return($graphs{$key}, $c);
            }
        }
    }

    # (the MOP, and what each call runs)
    Chalk::IR::Analysis::Calls->run( \%graphs, $data->{classes} );
    Chalk::IR::Transform::UnreadPhis->new->run($_) for grep { defined } values %graphs;
    @PHASE_GRAPHS = map { [ $_->[0], $graphs{ $_->[1] } ] } @PHASE_BLOCKS;
    # REGEX CODE BLOCK BODIES, by the name a match carries (code_bodies): the
    # lowering makes each a function the matcher calls.
    %CODE_GRAPHS = map { ( $_ => $graphs{$_} ) } grep { /::__(?:REGEXCODE|SUBSTREPL)__:/ } keys %graphs;
    # A LIST-CONTEXT COPY'S EVAL VALUE IS A LIST.
    for my $key (map { $_->{list} // () } values %CONTEXT_COPY) {
        for my $r (grep { $_->operation eq 'Region' && ( $_->eval_want // '' ) eq 'list' }
                   Chalk::IR::Analysis::Calls::_all_graph_nodes($graphs{$key})) {
            $_->set_stamp( Chalk::MOP::Type->named('List') ) for grep {
                $_->operation eq 'Phi' && blessed($_->region) && $_->region == $r
            } ($r->consumers // [])->@*;
        }
    }
    return \%graphs;
}

# load($wire) -> the graphs of a wire, each value with its type: what a test proves is made a node of
# its own (Pi) for as long as the types are worked out, and then the integer ranges they allow.
# %with is what the flow analysis is told (whole => false: others may call its subs).
# shortcut: a frontend that makes its own T1 should call the analyses itself, when Chalk has one.
sub load ( $class, $wire, %with ) {
    my $graphs = $class->untyped($wire);
    Chalk::IR::Transform::Pi->run($graphs);
    my $flow = Chalk::IR::Analysis::Flow->run( $graphs, numerals => false, %with );
    $flow->stamp_all;
    my $given = $flow->conversions;
    Chalk::IR::Transform::Pi->finish($graphs);
    Chalk::IR::Transform::Coercions->run( $graphs, $given );
    Chalk::IR::Analysis::Ranges->run($graphs);
    return $graphs;
}
