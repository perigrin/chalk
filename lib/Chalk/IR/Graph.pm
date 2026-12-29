# ABOUTME: Container for a complete Chalk computation graph with hash-cons scope.
# ABOUTME: Owns %cache and $cfg_counter; merge() hash-conses nodes into this graph.
use 5.42.0;
use utf8;
use experimental 'class';
use Chalk::IR::Node;   # edge_version: what a kept list is good for
no warnings 'experimental::class';

class Chalk::IR::Graph {
    # Legacy constructor params (optional, used by existing callers pre-Phase 2).
    # New code constructs empty graphs and accumulates via merge().
    field $start_param   :param(start)      = undef;
    field $returns_param :param(returns)    = [];
    field $schedule      :param :reader     = {};

    # The program's sealed MOP, reachable from any graph. Spec §6: the MOP is
    # an EDGE on the IR, not a value threaded alongside it, so a pass holding
    # only a graph can still reach the whole program. A setter rather than a
    # constructor param because the MOP is sealed only after every graph
    # exists -- the ordering is structural, not a convenience.
    field $mop :param :reader = undef;

    method set_mop ($m) { $mop = $m; return $self; }

    # Per-graph hash-cons cache (content-hash → node).
    # Scoped to this graph so consumer lists cannot leak across graphs.
    # Bidirectional traversal in nodes() relies on per-graph scope: consumer
    # lists never reach nodes from a different graph because each graph hash-
    # conses its own nodes.
    field %cache;

    # The last list nodes() made, and the edge version it was made at: no edge
    # moved and no member come or gone since, it is the list still.
    field $listed;
    field $listed_at;

    # Unique ID allocator for CFG nodes (If, Proj, Region, Loop, Start, Return, Unwind).
    # CFG nodes are never hash-consed; each call site gets a distinct node.
    field $cfg_counter = 0;

    ADJUST {
        # Seed the cache with any nodes provided at construction time.
        # This preserves semantics for legacy callers that pass start/returns.
        if (defined $start_param) {
            $self->_seed($start_param);
        }
        for my $r ($returns_param->@*) {
            $self->_seed($r) if defined $r;
        }
    }

    # Seed the cache with an already-constructed node. Used by legacy callers
    # and by the BFS traversal in nodes() to include transitively-reachable nodes.
    method _seed($node) {
        return unless defined $node && blessed($node);
        my $id = $node->id();
        return if exists $cache{$id};
        $listed = undef;
        $cache{$id} = $node;
    }

    # Hash-cons a freshly-constructed data node into this graph.
    # If an identical node (same content_hash) already exists, returns the existing one.
    # Otherwise adds the node to the cache and returns it.
    #
    # Per-call nodes (counter-suffixed ids: VarDecl#3, Assign#7, If#2, ...)
    # are keyed by id, never by content: two content-identical statement
    # effects are distinct members, and merge must return the node it was
    # handed — substituting a content-equal earlier member would silently
    # re-point a statement at the wrong side effect.
    method merge($node) {
        return unless defined $node && blessed($node);
        # Per-call ids are bare "Op#N" tokens; content-hash ids are
        # pipe-joined ("Op|...") and can END in an embedded per-call input
        # id ("LexicalAccess|...|VarDecl#3"), so the suffix alone is not enough.
        my $id = $node->id();
        $listed = undef;
        if (defined $id && $id !~ /\|/ && $id =~ /#\d+$/) {
            $cache{$id} = $node;
            return $node;
        }
        my $hash = $node->content_hash();
        if (exists $cache{$hash}) {
            return $cache{$hash};
        }
        $cache{$hash} = $node;
        return $node;
    }

    # Remove a node from the graph's cache. Used when a side-effect action
    # (e.g., AssignmentExpression refining a bare VarDecl) replaces an
    # earlier node with a refined version that should be the sole reachable
    # representative in the graph.
    method unmerge($node) {
        return unless defined $node && blessed($node);
        my $id = $node->id();
        $listed = undef;
        # Per-call nodes (bare "Op#N" ids, no pipe) are keyed by id only;
        # deleting by content_hash here could evict a content-identical
        # sibling that is a distinct effect.
        if (defined $id && $id !~ /\|/ && $id =~ /#\d+$/) {
            delete $cache{$id};
            return;
        }
        my $hash = $node->content_hash();
        delete $cache{$hash};
        # Also delete by id in case the node was added via _seed().
        delete $cache{$id} if defined $id && $id ne $hash;
        return;
    }

    # Allocate a unique CFG node id. CFG nodes (If, Proj, Region, Loop, Start,
    # Return, Unwind) are never hash-consed; each call returns a new id.
    method next_cfg_id() {
        return ++$cfg_counter;
    }

    # Returns the nodes that were explicitly merged/seeded into this graph —
    # the membership set ONLY, without the transitive input closure that
    # nodes() walks. Use when "belongs to this graph" matters (e.g. which
    # nodes are an ADJUST body's statements) rather than reachability.
    method members() {
        return [ values %cache ];
    }

    # Returns the Start node for this graph, derived from the cache.
    # Preserves legacy param when provided; otherwise scans the cache.
    method start() {
        return $start_param if defined $start_param;
        for my $node (values %cache) {
            return $node if ref($node) && $node->isa('Chalk::IR::Node::Start');
        }
        return undef;
    }

    # Returns Return/Unwind nodes for this graph, derived from the cache.
    # Preserves legacy param when provided; otherwise scans the cache.
    method returns() {
        return $returns_param if $returns_param->@*;
        my @r;
        for my $node (values %cache) {
            next unless ref($node);
            if ($node->isa('Chalk::IR::Node::Return')
                    || $node->isa('Chalk::IR::Node::Unwind')) {
                push @r, $node;
            }
        }
        return \@r;
    }

    method nodes() {
        # Returns a topologically-sorted list of nodes in this graph.
        #
        # This is the cross-repo walk-order contract; the corpus gate enforces it.
        # perl5-son's SoN::IR::Graph carries an independent implementation of the
        # same rules — the two are kept honest by the gate, not by sharing this
        # file.
        #
        # Two separate passes over two separate edge sets, deliberately not
        # conflated:
        #
        #   1. MEMBERSHIP: which nodes belong in the result. Walks both
        #      inputs() and consumers() from every cached node (bidirectional
        #      reachability) so a node connected to the graph only via a
        #      consumer pointer (e.g. a void statement-effect with no data
        #      consumer above it) is still found. Consumers are followed only
        #      when they are themselves in %cache -- this is the filter that
        #      keeps the walk graph-local: consumer pointers can reach
        #      foreign nodes (the Bootstrap singleton's hash-cons cache is
        #      process-wide) or orphan nodes (built by losing Earley
        #      alternatives and never merged into any graph), and those must
        #      not appear in the result.
        #
        #   2. ORDER: a topological sort of the membership set using ONLY
        #      producer edges (inputs, plus a Phi's region). A "consumer" is
        #      never a node's producer -- treating consumers as descend-first
        #      DFS children (as pass 1 must, for reachability) makes a
        #      post-order DFS finalize the consumer BEFORE the producer it
        #      reads, a real forward reference. This bit the loop-Phi case
        #      first (a Phi's init input can itself be a root visited before
        #      the Phi, pulling the Phi in early as a consumer-child) but is
        #      not specific to Phi -- any node with more than one path into
        #      the graph can race the same way. Ordering by producer edges
        #      only avoids that class of bug entirely; it is exactly the
        #      pre-unification SoN::IR::Graph::nodes() shape (which never
        #      walked consumers in its topo-sort), generalized to the
        #      unified Node hierarchy's region field.
        #
        # A LOOP header Phi's inputs[1] (the backedge value) is the one
        # exception: it necessarily closes a cycle back to the Phi through
        # the loop body, and the Chalk loader defer-patches exactly that
        # edge via set_backedge once every node has been loaded. Cutting
        # inputs[1] out of a loop Phi's producer edges is what makes it the
        # sole, sanctioned forward reference in the order.
        return [ $listed->@* ] if $listed && $listed_at == Chalk::IR::Node->edge_version;
        my $in_cache = sub ($n) {
            return false unless blessed($n);
            my $id = $n->id();
            return true if exists $cache{$id};
            # Per-call nodes (bare "Op#N" ids, no pipe) are keyed by id only
            # — a content-hash fallback would admit content-identical
            # orphans (e.g., losing Earley alternatives that were never
            # merged into any graph).
            return false if defined $id && $id !~ /\|/ && $id =~ /#\d+$/;
            return true if $n->can('content_hash')
                && exists $cache{$n->content_hash()};
            return false;
        };

        # --- Pass 1: membership, via bidirectional reachability. ---
        my %member;
        my @frontier = values %cache;
        $member{ $_->id() } = $_ for @frontier;
        while (@frontier) {
            my @next_frontier;
            for my $n (@frontier) {
                my @neighbors;
                for my $input ($n->inputs()->@*) {
                    if (ref($input) eq 'ARRAY') {
                        push @neighbors, grep { defined && blessed($_) } $input->@*;
                        next;
                    }
                    push @neighbors, $input if defined $input && blessed($input);
                }
                # (the version a node reads at is a producer of it, as an
                # input is: wire v2's mem_in)
                push @neighbors, $n->mem_in if $n->can('mem_in') && blessed($n->mem_in);
                if ($n->can('consumers')) {
                    for my $c ($n->consumers()->@*) {
                        push @neighbors, $c if $in_cache->($c);
                    }
                }
                for my $nb (@neighbors) {
                    next if exists $member{ $nb->id() };
                    $member{ $nb->id() } = $nb;
                    push @next_frontier, $nb;
                }
            }
            @frontier = @next_frontier;
        }

        # --- Pass 2: order, via a producer-edges-only DFS over the
        # membership set. ---
        # Iterative post-order DFS. Each stack frame is
        # [$node, $emit_phase]:
        #   $emit_phase = 0 — first visit; push children, then re-push
        #                     self with phase=1 so we finalize after
        #                     descendants complete (post-order).
        #   $emit_phase = 1 — finalize: move from temp to visited,
        #                     append to @order.
        # The earlier recursive implementation hit Perl's deep-recursion
        # warning at 100 frames on graphs produced by ~20KB+ source
        # files; this iterative form has no recursion depth bound (only
        # heap-bounded stack growth).
        my @order;
        my %visited;
        my %temp;
        my @stack;
        # Root order must be deterministic across process runs, not just
        # within one: `values %cache` iterates in Perl's per-process
        # randomized hash order, which is stable call-to-call in the SAME
        # process but differs across separate runs. With few seeded roots
        # (the legacy start/returns-only callers) the DFS is almost
        # entirely driven by input-edge recursion from those fixed roots,
        # so this went unnoticed; once a caller seeds many roots (e.g. a
        # full reachable-closure merge), root VISIT order becomes root
        # ITERATION order and leaks hash randomization into the result.
        # Sort by id for a stable root order; this changes nothing about
        # which nodes are visited (membership), only the order two
        # structurally-isomorphic graphs are walked in.
        for my $root (sort { $a->id() cmp $b->id() } values %member) {
            push @stack, [$root, 0];
        }

        # Helper: collect the producer nodes of $n (its predecessors) in
        # the order the recursive version would have visited them --
        # inputs (with array-of-arrayrefs flattening), plus a Phi's region
        # (referenced via a separate field, not inputs[]). The returned
        # list is what we push on the stack in REVERSE so pop()-LIFO
        # yields the original left-to-right visit order.
        my $producers_of = sub ($n) {
            my @preds;
            my $loop_phi = $n->operation() eq 'Phi'
                && defined $n->region()
                && $n->region()->operation() eq 'Loop';
            my $slot = -1;
            for my $input ($n->inputs()->@*) {
                $slot++;
                next if $loop_phi && $slot == 1;
                if (ref($input) eq 'ARRAY') {
                    for my $el ($input->@*) {
                        push @preds, $el
                            if defined $el && blessed($el);
                    }
                    next;
                }
                push @preds, $input
                    if defined $input && blessed($input);
            }
            if ($n->operation() eq 'Phi' && defined $n->region()) {
                push @preds, $n->region();
            }
            push @preds, $n->mem_in if $n->can('mem_in') && blessed($n->mem_in);
            return @preds;
        };

        while (@stack) {
            my $frame = pop @stack;
            my ($n, $phase) = $frame->@*;
            next unless blessed($n);

            if ($phase == 1) {
                # Finalize: post-order emit.
                delete $temp{$n->id()};
                $visited{$n->id()} = 1;
                push @order, $n;
                next;
            }

            # phase == 0: pre-visit.
            next if $visited{$n->id()};
            next if $temp{$n->id()};
            $temp{$n->id()} = 1;

            # Push our finalize-frame first so it's processed AFTER
            # all children — LIFO stack means children pop first.
            push @stack, [$n, 1];

            # Push producers in reverse so leftmost pops first,
            # matching the recursive visitor's left-to-right order.
            my @preds = $producers_of->($n);
            for my $p (reverse @preds) {
                push @stack, [$p, 0];
            }
        }

        ( $listed, $listed_at ) = ( \@order, Chalk::IR::Node->edge_version );
        return [@order];
    }

    # component -> @nodes: EVERY NODE OF THE GRAPH (a sub's body), not its
    # membership. nodes() walks data edges, and an if's condition hangs off
    # the If, which is reached by control: in `sub f { my $n = shift; if ($n)
    # {...} }` the shift is read only by the condition, so membership never
    # held it and the arguments went unbound ("reads 0 positional
    # argument(s)").
    #
    # BACKWARD from what membership holds -- inputs, control_in, a Region's
    # head -- and FORWARD only from a control node to what it controls (an
    # If's or a Loop's Projs, the statements a Proj or Region heads).
    # Following every consumer walked out of the graph through any node
    # another graph shared: the coercion passes once minted one Coerce for two
    # graphs, and g's walk counted f's shift as its own (review of 4e1e9969).
    method component() {
        my (%seen, @out);
        my %leaving;    # what is on the way out of a call that dies
        my @q = grep { blessed($_) } $self->nodes->@*;
        while (defined(my $n = shift @q)) {
            next if $seen{ refaddr($n) }++;
            push @out, $n;
            my $op = $n->operation;
            push @q, grep { blessed($_) } (
                $n->inputs->@*,
                ($n->can('mem_in')     ? $n->mem_in     : ()),
                ($n->can('control_in') ? $n->control_in : ()),
                ($n->can('head')       ? $n->head       : ()),
            );
            # @_ IS READ BY WHAT CONSUMES IT, and a `my (...) = @_` is consumed by
            # nothing: the walk reaches it from @_, or from a target it assigns
            # (as any list assign that is a record: binds_a_list).
            # Only the list assignment: an @_ hash-consed across graphs (an older
            # wire) has every sub's reads for consumers, and they are not ours.
            push @q, grep { blessed($_) && $_->operation eq 'Assign' } ($n->consumers // [])->@*
                if $op eq 'ArgsSource' && $n->can('consumers');
            push @q, grep {
                blessed($_) && $_->operation eq 'Assign'
                    && ( $_->binds_a_list || blessed($_->inputs->[-1]) && $_->inputs->[-1]->operation eq 'ArgsSource' )
            } ($n->consumers // [])->@*
                if $op eq 'LexicalAccess' && $n->can('consumers');
            # A CALL'S WAY OUT IF IT DIES is the graph's own, each step to its end.
            push @q, grep { blessed($_) && $_->operation eq 'Exc' } ($n->consumers // [])->@*;
            $leaving{ refaddr($n) } = 1
                if $op eq 'Exc' || $n->can('control_in') && blessed($n->control_in) && $leaving{ refaddr($n->control_in) };
            next unless ( $op =~ /\A(?:If|Loop|Proj|Region)\z/ || $leaving{ refaddr($n) } ) && $n->can('consumers');
            push @q, grep {
                blessed($_) && (
                    $_->operation eq 'Proj'
                    || ( $_->can('control_in') && blessed($_->control_in)
                         && refaddr($_->control_in) == refaddr($n) ) )
            } ($n->consumers // [])->@*;
        }
        return @out;
    }

    # program_nodes($return) -> every node of the program a Return (or any of
    # its nodes) is in: that graph, and the graph of every sub it calls,
    # walked through each node's inputs, control and consumers. A function of
    # a node, not a method: it starts from one, and from no node it is ().
    sub program_nodes($return) {
        my (%seen, @all);
        my @q = ($return);
        while (defined(my $n = shift @q)) {
            next unless blessed($n) && !$seen{ refaddr($n) }++;
            push @all, $n;
            push @q, grep { blessed($_) } $n->inputs->@*, ($n->can('mem_in') ? $n->mem_in : ()),
                ($n->can('control_in') ? $n->control_in : ()), ($n->consumers // [])->@*;
            if ($n->operation eq 'Call' && $n->can('target') && blessed(my $t = $n->target)) {
                push @q, $t->graph->returns->@* if $t->can('graph') && $t->graph;
            }
        }
        return @all;
    }

    # own_nodes($return) -> the program's OWN nodes: program_nodes less those
    # of the subs it calls, which are theirs.
    sub own_nodes($return) {
        my @all = program_nodes($return);
        my %callee;
        for my $c (grep { $_->operation eq 'Call' && blessed($_->can('target') ? $_->target : undef) } @all) {
            my $t = $c->target;
            next unless $t->can('graph') && $t->graph;
            $callee{ refaddr($_) } = 1 for $t->graph->component;
        }
        return grep { !$callee{ refaddr($_) } } @all;
    }
}
