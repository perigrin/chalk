# ABOUTME: Chalk::IR::Analysis::Calls: the program's MOP, built from the wire's classes, and what each call
# ABOUTME: runs: its sub, method, format or AUTOLOAD. Structure only, before any type is inferred.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Analysis;
use Chalk::IR::Graph;
use Chalk::IR::Node;
use Chalk::IR::NodeFactory;
use Chalk::MOP;
use Chalk::MOP::Sub;   # an anonymous callee's metaobject, from its graph
use Chalk::MOP::Type;

class Chalk::IR::Analysis::Calls :isa(Chalk::IR::Analysis) {

# run(\%graphs, $classes) -> \%graphs, each with the program's sealed MOP on it
# ($classes: the wire's `classes` section, or undef) and each call connected.
sub run ( $class, $graphs, $classes = undef ) {
    # A MOP always exists: a program with no classes still has `main`.
    my $mop = _replay_classes( ref $classes eq 'HASH' ? $classes : {}, $graphs );
    $_->set_mop($mop) for values %$graphs;
    # ...and the MOP reaches every graph (T1 spec section 6): a pass given one
    # graph can still reach its siblings.
    $mop->register_graphs($graphs);
    _answer_sub_defined($graphs);
    _rewrite_tied_scalars($graphs);
    _attach_call_targets( $graphs, $mop );
    _class_of_self_chains( $graphs, $mop );
    _attach_glob_bound_subs( $graphs, $mop );
    _attach_autoload( $graphs, $mop );
    _attach_formats( $graphs, $mop );
    _target_calls_through_named_refs( $graphs, $mop );
    return $graphs;
}

# _replay_classes($classes, \%graphs) — rebuild a sealed Chalk::MOP from the
# declarative class section, wiring each method to its loaded graph. Parents are
# declared before children so `superclass =>` can reference the parent's class.
sub _replay_classes ($classes, $graphs) {
    my $mop = Chalk::MOP->new;

    for my $name (_classes_in_parent_order($classes)) {
        my $cd     = $classes->{$name};
        my $parents = parents_of($cd);
        # (one that has several is given none here: what looks a method up asks for `parents`)
        my $parent = $parents && $parents->@* == 1 ? $parents->[0] : undef;
        my $super  = (defined $parent && length $parent)
            ? $mop->for_class($parent)
            : undef;

        my $cls = $mop->declare_class($name,
            (defined $super  ? (superclass  => $super)  : ()),
            (defined $parent ? (parent_name => $parent) : ()),
            parents  => $parents,
            is_class => ( $cd->{is_class} ? true : false ),
        );
        # Recorded so a post-seal pass can tell a DECLARED class from the
        # `main` Chalk::MOP seeds unconditionally.
        $mop->mark_declared($name);
        # ITS SYMBOLS (main's, from B::SoN's package record): what its stash
        # holds; none claimed where the record gives none.
        $cls->declare_symbols( $cd->{symbols}, $cd->{symbols_unknown} // [] )
            if ref $cd->{symbols} eq 'HASH';

        for my $f (($cd->{fields} // [])->@*) {
            my $vname = $f->{name} // '$?';
            my @attrs;
            push @attrs, ':param'  if $f->{is_param};
            push @attrs, ':reader' if $f->{is_reader};
            my $is_reader = $f->{is_reader} ? true : false;

            # A field default (4c-1b) rides as a graph-ref whose Return value is
            # the default Constant; wire it as default_value + has_default.
            my ($default_node, $has_default);
            if (defined $f->{default_ref}
                && (my $dg = $graphs->{ $f->{default_ref} })) {
                my ($dret) = $dg->returns->@*;
                $default_node = $dret ? $dret->inputs->[0] : undef;
                $has_default  = defined $default_node;
            }

            # AN AGGREGATE FIELD (`field %h`, `field @a`) is the object's reference
            # to a hash or an array of its own; B::SoN declares no type for it
            # (pvm 242). (A default's type, Hash or Array, is what it is to.)
            my $field_type = $f->{type};
            $field_type = $vname =~ /\A%/ ? 'HashRef' : 'ArrayRef'
                if $vname =~ /\A[%\@]/ && ( !defined $field_type || $field_type =~ /\A(?:Array|Hash)\z/ );

            # THE DEFAULT AS CODE: its graph, which the class's constructor
            # (K::new) calls on the object being built.
            my $dgraph = defined $f->{default_ref} ? $graphs->{ $f->{default_ref} } : undef;
            $cls->declare_field($vname,
                ($dgraph ? (initializer => Chalk::MOP::Phaser::FieldInit->new(graph => $dgraph,
                    ( defined $f->{default_context} ? ( context => $f->{default_context} ) : () ))) : ()),
                sigil      => substr($vname, 0, 1),
                param_name => $f->{param_name},
                attributes => \@attrs,
                is_reader  => $is_reader,
                (defined $field_type ? (type => $field_type) : ()),
                ($has_default
                    ? (default_value => $default_node, has_default => true)
                    : ()),
                ($f->{default_unmodeled} ? (default_unmodeled => true) : ()),
            );
        }

        my $methods = $cd->{methods} // {};
        # The producer DECLARES each method's return type in the
        # method_return_types sibling map; the loader CARRIES it, exactly as
        # declare_sub below carries a sub's. A wire without the entry
        # predates the declaration and arrives as `Unknown` -- the lattice
        # top -- never as undef. `Unknown` is a real type meaning
        # "inference has not determined this"; undef is an ABSENCE, and an
        # absence forces every downstream consumer to invent its own meaning.
        my $wire_rts = $cd->{method_return_types} // {};

        # THE DECLARED SIGNATURE, from the same metadata channel as the return
        # type. `method_signatures` ships {kind, invocant, mandatory, optional,
        # params:[{index,name,sigil}]} and the loader read it NOWHERE -- it
        # appeared only in test fixtures.
        #
        # The declaration is not recoverable from the graph, which is why this
        # has to be carried rather than derived: the producer emits a Parameter
        # node only for a parameter the body READS, so `method m($k) { 42 }`
        # has none at all and `method m($a,$b) { $b }` has only index 1. An
        # arity scanned out of the graph undercounts both, and the resulting
        # signature disagrees with every call site.
        my $wire_sigs = $cd->{method_signatures} // {};
        for my $mname (sort keys %$methods) {
            # NOT declare_sub's die-on-missing-graph rule, deliberately.
            # An agentic review proposed mirroring it here on symmetry
            # grounds; MEASURED, that regresses a passing test. Real producer
            # wire declares methods whose graph is legitimately absent from
            # the loaded set (SoN::FromOptree::StackSim::merge), and
            # call-target-is-a-metaobject.t asserts the loader keeps going and
            # reports the disagreement at the CALL rather than aborting the
            # whole load. Subs and methods differ here: a sub is recorded only
            # after translate() succeeds, so its absence really is a
            # contradiction; a method's is not.
            my $graph = $graphs->{ $methods->{$mname} };
            # `params` is the DECLARED list, ordered by index and dense --
            # index N is position N, with no holes -- so a consumer can pair
            # parameter N with argument N positionally. A wire predating
            # method_signatures leaves it empty, which is the same "absent"
            # answer the graph-derived arity used to give, so nothing regresses
            # against an old wire; it simply stops improving.
            #
            # ONLY A `declared` SIGNATURE HAS POSITIONAL PARAMETERS. A method
            # written without one (`method get { $n }`) still ships a signature
            # record, as kind=implicit with a SLURPY `@_` standing in the params
            # list -- mandatory 0, optional 0, slurpy '@'. That entry is not a
            # positional parameter and counting it declares arity 1 for a method
            # that takes none, which refuses every call to it.
            #
            # Keyed on `kind` rather than on the params list being non-empty,
            # because the implicit form's list is NOT empty -- it holds the
            # slurpy. Reading the shape instead of the label is what made this
            # look like a working fix on three of four cases.
            my $sig = $wire_sigs->{$mname};
            my @params;
            if ($sig && ($sig->{kind} // '') eq 'declared'
                     && ref($sig->{params}) eq 'ARRAY') {
                # Positionals only: a trailing slurpy (`method m($a, @rest)`)
                # binds no single argument slot, so it is not part of the
                # positional arity the ABI emits.
                my %by_index = map  { $_->{index} => $_ }
                               grep { defined $_->{index}
                                      && ($_->{sigil} // '$') eq '$' }
                               $sig->{params}->@*;
                my $max = (sort { $a <=> $b } keys %by_index)[-1];
                @params = map { $by_index{$_} // { index => $_ } } 0 .. $max
                    if defined $max;
                # A SLURPY ARRAY OR HASH LAST is one formal more -- the
                # arguments past the scalars, which the call passes as an array
                # (`method f(@g)` declared none, and every call refused: pvm
                # 231). Its record keeps the sigil, which is how the ABI knows it.
                my ($sl) = grep { ($_->{sigil} // '') =~ /\A[\@%]\z/ && defined $_->{index} } $sig->{params}->@*;
                push @params, { %$sl, index => scalar @params } if $sl;
            }

            $cls->declare_method($mname,
                # (its body: the loaded graph, else an empty one -- the MOP
                # makes none)
                graph => $graph // Chalk::IR::Graph->new,
                return_type => ($wire_rts->{$mname} // 'Unknown'),
                params      => \@params,
                signature   => $sig,
            );
        }

        # Subs (1b): a `sub` is not a `method` -- it carries no implicit
        # invocant -- so it replays into a MOP::Sub rather than a MOP::Method.
        # The wire distinguishes them at the producer (CvFLAGS & CVf_METHOD).
        #
        # This is the metadata channel that lets consumers STOP recovering
        # sub-level facts by scanning the graph: uses_args in particular cannot
        # be derived reliably, since `@_` has three IR spellings and vanishes
        # entirely for `my ($a,$b) = @_`.
        my $subs = $cd->{subs} // {};
        for my $sname (sort keys %$subs) {
            my $sd  = $subs->{$sname};
            my $key = $sd->{graph} // '';
            # REFUSE a record whose graph is missing rather than declaring a
            # graph-less MOP::Sub. (MOP::Sub's `graph` once defaulted to a fresh
            # EMPTY Chalk::IR::Graph, not undef, so a consumer's `defined`
            # check cannot tell "no body" from "a body" -- it would inline
            # nothing and silently produce a wrong answer. The producer records
            # a sub only after its translate() succeeds, so a missing graph
            # means the wire and the graph set disagree; say so loudly.
            my $graph = $graphs->{$key}
                or die "GAP: class '$name' declares sub '$sname' with graph key "
                     . "'$key', which is not in the loaded graph set.";
            # The producer DECLARES the return type; the loader CARRIES it. A
            # wire without the field predates the declaration and arrives as
            # `Unknown` -- the lattice top -- never as undef. `Unknown` is a
            # real type meaning "inference has not determined this"; undef is
            # an ABSENCE, and an absence forces every downstream consumer to
            # invent its own meaning for it.
            $cls->declare_sub($sname,
                graph       => $graph,
                params      => ($sd->{params} // []),
                uses_args   => ($sd->{uses_args} ? true : false),
                lvalue      => ($sd->{lvalue} ? true : false),
                return_type => ($sd->{return_type} // 'Unknown'),
                ($sd->{signature} ? (signature => $sd->{signature}) : ()),
            );
        }

        # ADJUST blocks (4c-1b): each rides as a graph-ref; replay via
        # declare_adjust with the loaded graph.
        for my $aref (($cd->{adjusts} // [])->@*) {
            my $ag = $graphs->{$aref} or next;
            $cls->declare_adjust(graph => $ag);
        }
        # ITS CONSTRUCTOR (K::new): a sub of @_, the invocant first.
        if ( defined( my $ck = $cd->{constructor} ) ) {
            my $cg = $graphs->{$ck}
                or die "GAP: class '$name' names constructor '$ck', which is not in the loaded graph set.";
            $cls->declare_constructor( Chalk::MOP::Sub->new(name => 'new', class => $cls, graph => $cg,
                params => ['@_'], uses_args => true) );
        }
        # ITS FIELD SETUP (K::__INITFIELDS): a sub of @_, the object first.
        if ( defined( my $ik = $cd->{init_fields} ) ) {
            my $ig = $graphs->{$ik}
                or die "GAP: class '$name' names field setup '$ik', which is not in the loaded graph set.";
            $cls->declare_field_setup( Chalk::MOP::Sub->new(name => '__INITFIELDS', class => $cls, graph => $ig,
                params => ['@_'], uses_args => true) );
        }
        # A followed module's subs the program never reaches: names only.
        $cls->declare_unloaded($_) for sort +($cd->{unloaded} // [])->@*;
        # Its overloading by method name (audit 8 R25).
        $cls->declare_overload( $_, $cd->{overloads}{$_} ) for sort keys +( $cd->{overloads} // {} )->%*;
        $cls->declare_overload_fallback if $cd->{overload_fallback};
    }

    $mop->seal;

    return $mop;
}

# parents_of($record) -> [ the names in the @ISA of a class of the wire ], undef where B::SoN does not know them.
sub parents_of ($record) {
    return $record->{parents} if exists $record->{parents};
    # (the older form: one name, or undef for none, for several and for what is not known)
    return defined $record->{parent} ? [ $record->{parent} ] : undef;
}

# _classes_in_parent_order($classes) — class names sorted so a parent always
# precedes its children (a child's superclass must already be declared).
sub _classes_in_parent_order ($classes) {
    my @order;
    my %placed;
    my %placing;
    my $place;
    $place = sub ($name) {
        # %placing is the cycle guard, and it must be SEPARATE from %placed:
        # a class is marked placed only AFTER its parent is, so on a cyclic
        # chain %placed alone never stops the descent and the walk recurses
        # until memory is exhausted -- not a catchable error, just a dead
        # process. The loader is defensive over JSON of unknown provenance, so
        # a malformed wire must fail in a way a caller can catch.
        #
        # The MOP OBJECT graph cannot cycle (superclass is constructor-only and
        # parents are declared first); the risk is one layer earlier, on the raw
        # wire records. _stamp_method_call_reprs already guards the same
        # `parents` chain this way.
        return if $placed{$name} || $placing{$name}++;
        my $parents = parents_of( $classes->{$name} ) // [];
        for my $parent ( $parents->@* ) { $place->($parent) if exists $classes->{$parent} }
        $placed{$name} = 1;
        push @order, $name;
    };
    $place->($_) for sort keys %$classes;
    return @order;
}

# _all_graph_nodes($g) -> ($g->nodes PLUS control-chain nodes), deduped by id.
# $g->nodes walks inputs from the returns' value only, so a Call embedded in an
# if CONDITION (`if (($x = foo(1)) == 1)`) -- reached via control_in, not the
# Return value chain -- is absent. The call-stamping passes must see it to type
# the Call result (and thus the `$x = foo(1)` Assign consuming it).
sub _all_graph_nodes ($g) {
    my %seen;
    my @out;
    for my $n ($g->nodes->@*, _control_chain_nodes($g)) {
        next unless blessed($n);
        push @out, $n unless $seen{ $n->id }++;
    }
    return @out;
}

# _control_chain_nodes($graph) — the statement-effect nodes reachable ONLY via
# control_in (an element-store Assign / void Call demoted to control_in), PLUS
# their transitive input closure. $g->nodes walks inputs from the returns' value
# only, so a store's value subtree (e.g. `$a[0] = $b[0]`, where $b[0] is reached
# only through the store) is otherwise unseen and stays untyped. Follows
# control_in from every returns() node, then closes over inputs of each.
#
# A loop-body / branch-body store whose RESULT is never read (no value edge and
# no post-body read observes its memory) is reachable only through the body's
# control node (a Proj). The Return's control_in chain reaches the Loop/If via
# the exit Region's inputs, but the BODY Proj hangs off the Loop/If as a
# consumer, and the store hangs off that body Proj as a consumer. So this walk
# also follows consumers that are Projs (the CFG body entry) or statement effects
# (nodes carrying a control_in — the stores themselves). The consumer step is
# scoped to those two kinds — arbitrary value fan-out is not pulled in — so it
# discovers control-only-reachable stores without over-collecting (019f3559).
sub _control_chain_nodes ($graph) {
    my %seen;
    my @out;
    # Seed: the control_in predecessor of each return + effect in the chain,
    # PLUS any trailing void statement-effect Calls carried as extra Return
    # inputs. A void method call (`$c->inc;`) is not the return value, so the
    # loader keeps it as inputs[1..] rather than demoting it to control_in; its
    # own control_in chain threads the preceding void effects. Seeding from it
    # here lets those effects be discovered and repr-stamped (else the backend
    # NO-REPR guard fires on a non-tail void Call).
    my @q;
    for my $r (grep { blessed($_) } $graph->returns->@*) {
        my $c = $r->can('control_in') ? $r->control_in : undef;
        push @q, $c if defined $c && blessed($c);
        if ($r->can('inputs') && defined $r->inputs) {
            my @ins = $r->inputs->@*;
            push @q, grep {
                blessed($_) && $_->can('control_in') && defined $_->control_in
            } @ins[ 1 .. $#ins ];
        }
    }
    while (my $n = shift @q) {
        next unless blessed($n);
        next if $seen{ $n->id }++;
        push @out, $n;
        # Follow control_in (chained effects) AND inputs (the effect's operands).
        my $c = $n->can('control_in') ? $n->control_in : undef;
        push @q, $c if defined $c && blessed($c);
        push @q, grep { blessed($_) } $n->inputs->@*
            if $n->can('inputs') && defined $n->inputs;
        # Follow consumers that are body Projs (the CFG entry into a loop/branch
        # body) or statement effects (nodes carrying a control_in — the stores
        # themselves): a body-nested store hangs off its body Proj as a consumer,
        # and that Proj hangs off the Loop/If as a consumer, so consumers are the
        # only edges that reach it.
        if ($n->can('consumers') && defined $n->consumers) {
            push @q, grep {
                blessed($_)
                    && ($_->operation eq 'Proj'
                        || ($_->can('control_in') && defined $_->control_in))
            } $n->consumers->@*;
        }
    }
    return @out;
}

# _answer_sub_defined(\%graphs): B::SoN's `defined &NAME` asked where the program
# runs (SubDefined: its answer as compiled, and the graphs whose run may change
# it) IS that answer -- unless one of those graphs may run here (the loader's
# reach), or is a module sub B::SoN refused and a graph that runs calls, or is
# none the wire knows that a running graph calls (by its name, or a method of
# its short name -- a module B::SoN loads but does not follow, as Errno for %!):
# then refused by name. (A program's own subs are all
# loaded, so each counts as one that may run.)
sub _answer_sub_defined ($graphs) {
    my $factory = Chalk::IR::NodeFactory->new();
    no warnings 'once';
    my $run = \%Chalk::IR::Loader::RUN;
    my $refused = \%Chalk::IR::Loader::REFUSED;
    my $called = \%Chalk::IR::Loader::REFUSED_CALLED;
    my $wire = \%Chalk::IR::Loader::ON_WIRE;
    my $called_name = \%Chalk::IR::Loader::CALLED;
    for my $g (values %$graphs) {
        my @nodes = _all_graph_nodes($g);
        for my $q (grep { $_->operation eq 'SubDefined' } @nodes) {
            my ($by) = grep { $run->{$_} || $called->{$_} || !$wire->{$_} && !$refused->{$_} && ( $called_name->{$_} || $called_name->{ s{\A.*::}{}r } ) } $q->unless->@*;
            die "GAP: `defined &" . $q->name . "` may change as the program runs ($by may run)\n" if defined $by;
            my $k = $factory->make('Constant', const_type => 'boolean', value => ( $q->answer ? 1 : '' ));
            $k->set_stamp( Chalk::MOP::Type->named('Boolean') );
            for my $c (grep { my $c = $_; grep { blessed($_) && refaddr($_) == refaddr($q) } $c->inputs->@* } @nodes) {
                $_ = $k for grep { blessed($_) && refaddr($_) == refaddr($q) } $c->inputs->@*;
                $k->add_consumer($c);
            }
        }
    }
    return;
}

# %TIED: the tie Calls _rewrite_tied_scalars rewrote around (by refaddr):
# lowered as TIESCALAR on the class they name (Context's _lower_tie).
our %TIED;


# _rewrite_tied_scalars(\%graphs): a tie of a lexical scalar x to CLASS, where the tie is
# on its graph's straight line (no arm or loop holds it), and $x is one
# LexicalAccess nothing stores, refers to or unties: its read becomes
# CLASS's FETCH on the tie's object, and a tied() of x the object. One read at
# most -- each would run FETCH, and a method call is lowered once -- and
# only after the tie. tied() of what nothing ties is undef.
sub _rewrite_tied_scalars ($graphs) {
    %TIED = ();
    my $factory = Chalk::IR::NodeFactory->new();
    my $is_call = sub ($n, $name) {
        $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'builtin' && ( $n->name // '' ) eq $name
    };
    my $back = sub ($n) {
        my $op = $n->operation;
        return $op =~ /\A(?:Region|Loop|Proj)\z/ ? $n->inputs->[0] : $n->can('control_in') ? $n->control_in : undef;
    };
    for my $g (values %$graphs) {
        my @nodes = _all_graph_nodes($g);
        my %tied_vars;
        TIE: for my $tie (grep { $is_call->($_, 'tie') } @nodes) {
            my ($var) = $tie->inputs->@*;
            next unless blessed($var) && $var->operation eq 'LexicalAccess' && ( $var->sigil // '$' ) eq '$';
            next if grep { $_->operation eq 'LexicalAccess' && ( $_->name // '' ) eq ( $var->name // '' )
                           && refaddr($_) != refaddr($var) } @nodes;
            # On the straight line: back to Start through no arm or loop.
            for (my $c = $tie->control_in; ; $c = $back->($c)) {
                next TIE unless blessed($c);
                last if $c->operation eq 'Start';
                next TIE if $c->operation =~ /\A(?:Proj|Region|Loop)\z/;
            }
            my $after = sub ($n) {
                for (my $c = $n; blessed($c); $c = $back->($c)) {
                    return 1 if refaddr($c) == refaddr($tie);
                    return 0 if $c->operation eq 'Start';
                }
                return 0;
            };
            # By the graph's nodes: a consumer list can miss a reader.
            my @readers = grep { my $c = $_; refaddr($c) != refaddr($tie)
                && grep { blessed($_) && refaddr($_) == refaddr($var) } $c->inputs->@* } @nodes;
            my @tieds = grep { $is_call->($_, 'tied') } @readers;
            my @reads = grep { !$is_call->($_, 'tied') } @readers;
            my $uses = 0;
            for my $r (@reads) { $uses += grep { blessed($_) && refaddr($_) == refaddr($var) } $r->inputs->@* }
            next if $uses > 1 || grep {
                $_->operation =~ /\A(?:Assign|Ref|CompoundAssign|Increment)\z/ || $is_call->($_, 'untie')
            } @reads;
            # Each statement the read, or a tied(), reaches runs after the tie.
            my (@q, %seen) = (@reads, @tieds);
            while (defined(my $n = shift @q)) {
                next if $seen{ refaddr($n) }++;
                if ($n->can('control_in') && blessed($n->control_in) || $n->operation eq 'If') {
                    next TIE unless $after->($n);
                    next;
                }
                next if $n->operation eq 'Phi';
                push @q, grep { blessed($_) } ( $n->consumers // [] )->@*;
            }
            $TIED{ refaddr($tie) } = 1;
            $tied_vars{ refaddr($var) } = $tie;
            for my $r (@reads) {
                my $fetch = $factory->make('Call', dispatch_kind => 'method', name => 'FETCH',
                    inputs => [$tie], want => 'scalar');
                $fetch->set_stamp( Chalk::MOP::Type->named('Scalar') );   # FETCH's value, by its tag
                # Read as the variable was typed: its readers expect that.
                my $v = $fetch;
                if (!$var->is_untyped && !$var->stamp_is('Scalar')) {
                    $v = $factory->make('Coerce', inputs => [$fetch], from_repr => 'Scalar', to_repr => $var->stamp->plain->name);
                    $v->set_stamp( $var->stamp );
                }
                $_ = $v for grep { blessed($_) && refaddr($_) == refaddr($var) } $r->inputs->@*;
                $var->remove_consumer($r);
                $v->add_consumer($r);
            }
        }
        # tied(): the tie's object, or undef where nothing ties it.
        for my $t (grep { $is_call->($_, 'tied') } @nodes) {
            my ($var) = $t->inputs->@*;
            next unless blessed($var) && $var->operation eq 'LexicalAccess';
            my $tie = $tied_vars{ refaddr($var) };
            next if !$tie && grep { $is_call->($_, 'tie') && refaddr($_->inputs->[0] // 0) == refaddr($var) } @nodes;
            my $v = $tie // do {
                my $u = $factory->make('Constant', const_type => 'undef', value => undef);
                $u->set_stamp( Chalk::MOP::Type->named('Undef') );
                $u;
            };
            for my $c (grep { my $c = $_; grep { blessed($_) && refaddr($_) == refaddr($t) } $c->inputs->@* } @nodes) {
                $_ = $v for grep { blessed($_) && refaddr($_) == refaddr($t) } $c->inputs->@*;
                $v->add_consumer($c);
            }
            # (replaced, it reads nothing: B::SoN's memory version for it --
            # an external read's, wire v2 stage 7 -- would have it made)
            $t->set_mem_in(undef);
        }
    }
    return;
}

# _attach_call_targets(\%graphs, $mop, $classes) — give each resolved direct Call its
# callee METAOBJECT.
#
# The MOP is Chalk's deliberate divergence from classic Sea of Nodes: a flat
# graph dissolves declarations into itself, while Chalk keeps metaobjects
# alongside so a consumer can ASK rather than pattern-match. Every sub-level
# scan in this file exists because the B::SoN path skipped that layer.
#
# Keyed by the callee's fully-qualified name (`main::f`), which is how the
# producer names the graph and how declare_sub records the metaobject.
sub _attach_call_targets ($graphs, $mop) {
    my %anon;   # one metaobject per anonymous body, however many calls name it
    for my $gname (sort keys $graphs->%*) {
        for my $node (_all_graph_nodes($graphs->{$gname})) {
            # A SORT'S COMPARATOR is a body like an anonymous sub's.
            if ($node->operation eq 'Call' && $node->can('sort_cmp_body') && defined $node->sort_cmp_body
                    && !defined $node->sort_cmp_sub && $graphs->{ $node->sort_cmp_body }) {
                my $cname = $node->sort_cmp_body;
                $node->set_sort_cmp_sub($anon{$cname} //= Chalk::MOP::Sub->new(
                    name => $cname, class => $mop->for_class('main'),
                    graph => $graphs->{$cname}, params => ['@_'], uses_args => true));
            }
            # A CODE REFERENCE KNOWS ITS SUB: an indirect call that reaches it
            # runs that sub -- the same metaobject a direct Call naming it has.
            if ($node->operation eq 'AnonSub' && !defined $node->sub) {
                my $cname = $node->name // '';
                $node->set_sub($anon{$cname} //= Chalk::MOP::Sub->new(
                    name => $cname, class => $mop->for_class('main'),
                    graph => $graphs->{$cname}, params => ['@_'], uses_args => true))
                    if $graphs->{$cname};
                next;
            }
            next unless $node->operation eq 'Call'
                && $node->can('dispatch_kind')
                && $node->can('set_target')
                && !defined $node->target;

            my $kind = $node->dispatch_kind // '';

            # METHOD dispatch. The Call already knows its statically-resolved
            # class; the method itself is found by asking the CLASS, whose
            # find_method walks the superclass chain -- so an inherited call
            # lands on the DECLARING class's metaobject. Chalk::MOP::find_method
            # would answer too, but by scanning `values %classes` in hash order
            # and returning the first name match: a guess, not a resolution.
            #
            # `new` is the backend-synthesized constructor -- no metaobject
            # exists for it -- and a `:reader` accessor is synthesized too. Both
            # are legitimately target-less; only a genuine method resolves here.
            if ($kind eq 'method') {
                my $cls = defined $node->class_name
                    ? $mop->for_class($node->class_name) : undef;
                my $m = $cls ? $cls->find_method($node->name // '') : undef;
                # A PACKAGE'S METHOD IS ITS SUB: blessed-hash OO declares no
                # `method`, so a name the class does not know as one is the
                # package sub of that name, if it has one (not inherited).
                ($m) = grep { $_->name eq ( $node->name // '' ) } $cls->subs
                    if !$m && $cls;
                # ...or its parents' (`use parent`, a constant @ISA). A
                # `X::SUPER::m` starts at X's parent -- X the package the
                # call was compiled in.
                if (!$m) {
                    my ($want, $start) = ($node->name // '', $cls);
                    if ($want =~ /\A(.+)::SUPER::(\w+)\z/) {
                        my $x = $mop->for_class($1);
                        ($want, $start) = ($2, $x ? $x->superclass : undef);
                        $m = $start->find_method($want) if $start;
                    }
                    else { $start = $cls ? $cls->superclass : undef }
                    for (my $c = $start; $c && !$m; $c = $c->superclass) {
                        ($m) = grep { $_->name eq $want } $c->subs;
                    }
                }
                $node->set_target($m) if $m;
                next;
            }

            next unless $kind eq 'direct';

            # AN ANONYMOUS SUB HAS A GRAPH AND NO SUB RECORD: B::SoN records
            # only named subs, and `main::__PROGRAM__::__ANON__:1:2` would not
            # split below anyway. The Call names its callee graph exactly, so
            # the graph is the metaobject's source -- the producer's own
            # resolution does the same (B::SoN _callee_return_type).
            my $cname = $node->name // '';
            # (AN EVAL STRING'S COMPILED BODY, `::__EVAL__:LINE:N`, is one too.)
            if ($cname =~ /::__(?:ANON|EVAL)__:\d+:\d+\z/ && $graphs->{$cname}) {
                $node->set_target($anon{$cname} //= Chalk::MOP::Sub->new(
                    name => $cname, class => $mop->for_class('main'),
                    graph => $graphs->{$cname}, params => ['@_'], uses_args => true));
                next;
            }

            # A CLASS'S FIELD SETUP, called by its constructor or a
            # subclass's setup.
            if ( $cname =~ /\A(.+)::__INITFIELDS\z/ && $graphs->{$cname} ) {
                my $pc = $mop->for_class($1);
                $node->set_target( $pc && $pc->field_setup
                    // die "GAP: direct call to '$cname', which is no class's field setup\n" );
                next;
            }

            # A FIELD'S DEFAULT OR AN ADJUST BLOCK, called by its class's
            # constructor: the metaobject whose graph it is (a method of no
            # parameters, the object first).
            if ( $cname =~ /\A(.+)::__(DEFAULT|ADJUST)_\d+\z/ && ( my $pg = $graphs->{$cname} ) ) {
                my ( $pc, $what ) = ( $mop->for_class($1), $2 );
                my ($ph) = grep { refaddr( $_->graph // 0 ) == refaddr($pg) }
                    !$pc ? () : $what eq 'DEFAULT' ? ( grep { defined } map { $_->initializer } $pc->fields ) : $pc->adjust_blocks;
                die "GAP: direct call to '$cname', which no field default or ADJUST block of its class is\n" unless $ph;
                $node->set_target($ph);
                next;
            }

            my ($cls_name, $sub_name) = ($node->name // '') =~ /^(.*)::([^:]+)$/;
            my $cls = defined $cls_name ? $mop->for_class($cls_name) : undef;
            my ($sub) = $cls
                ? (grep { $_->name eq $sub_name } $cls->subs)
                : ();
            # A METHOD OF A CLOSED CLASS called direct (B::SoN: `$self->m` where
            # nothing subclasses the class): its own method, the object first.
            if (!$sub && $cls && $mop->was_declared($cls_name)) {
                my ($m) = grep { $_->name eq $sub_name } $cls->methods;
                if ($m) { $node->set_target($m); next }
            }

            if ($sub) {
                # A CALL OF A SUB WITH A COPY FOR ITS CONTEXT (Chalk::IR::Loader's
                # CONTEXT_COPY) runs that copy.
                my $want = $node->can('want') ? $node->want // '' : '';
                my $copy = ( $Chalk::IR::Loader::CONTEXT_COPY{ $node->name // '' } // {} )->{$want};
                if (defined $copy && $graphs->{$copy}) {
                    $sub = $anon{$copy} //= Chalk::MOP::Sub->new(
                        name => $sub->name, class => $cls, graph => $graphs->{$copy},
                        params => $sub->params, uses_args => $sub->uses_args,
                        signature => $sub->signature, return_type => $sub->return_type,
                        context => $want);
                    # The call is this site's alone: a list-context one is typed
                    # as the list it is.
                    $node->set_stamp( Chalk::MOP::Type->named('List') )
                        if $want eq 'list' && $Chalk::IR::Loader::CONTEXT_COPY_EVAL{$copy};
                }
                $node->set_target($sub);
                next;
            }

            # NO METAOBJECT. That is fine for a genuinely unresolvable callee (a
            # builtin, or a package outside the emission filter) -- those have no
            # graph either, and the backend's own GAP names them.
            #
            # But a callee with a resolved GRAPH and no metaobject is a
            # DISAGREEMENT between the two halves of the wire, and it is
            # reachable: the producer writes $graphs->{$full_name}
            # UNCONDITIONALLY and only then calls _record_sub, which returns
            # early for a `method` CV and for a `:reader` accessor. Measured --
            # `Widget::go($w)` on a class method gives rg=SET, target=UNDEF.
            #
            # The backend now resolves THROUGH the metaobject, so this would
            # surface there as "an unknown or builtin sub" -- actively wrong,
            # since the sub is neither. Say what is really true, here, where both
            # facts are in hand.
            # NO METAOBJECT. Quiet for a callee that is not the program's own
            # code -- a builtin, or an ambient module sub perl loaded along the
            # way (Carp::ret_summary and friends have a graph but deliberately
            # no sub record: B::SoN keys that on CV->FILE eq $0). Those simply
            # are not callable here, and the backend's own GAP says so.
            #
            # LOUD when the class IS in the MOP but the sub is not: that is a
            # genuine disagreement between the two halves of the wire, and it is
            # reachable -- the producer writes the graph unconditionally, then
            # _record_sub returns early for a `method` CV and for a `:reader`
            # accessor. Measured: `Widget::go($w)` on a class method gives a
            # graph with no metaobject. Resolving through the metaobject would
            # otherwise report "an unknown or builtin sub", which is wrong.
            die "GAP: direct call to '" . ($node->name // '?') . "' names class "
              . "'$cls_name', which IS in the MOP, but no sub '$sub_name' is "
              . "recorded on it. A `method` or `:reader` CV is emitted as a "
              . "graph but deliberately not recorded as a sub "
              . "(B::SoN::_record_sub's early returns), so it cannot be called "
              . "in sub form."
                #
                # `$mop->was_declared` is load-bearing: Chalk::MOP's
                # ADJUST seeds class `main` on EVERY load, so its presence in
                # the MOP is NOT evidence the wire declared it. Without this,
                # a wire carrying subs and no `classes` key (the two are
                # independent) made every top-level sub call look like a class
                # contradicting itself, and the loader died on a program shape
                # it had loaded a commit earlier. Only a class the wire
                # actually DECLARED can contradict itself.
                if $cls
                && $mop->was_declared($cls_name)
                && exists $graphs->{ $node->name // '' };
        }
    }
    return;
}

# _attach_glob_bound_subs($graphs, $mop): `*name = sub { ... }` -- an
# EntryWrite of an AnonSub to `&name` -- makes the direct calls of `name`
# that FOLLOW it on the same graph's control chain calls of that sub. Only
# when nothing makes that less than certain: the one write of `&name` in the
# program, no sub declared by that name, and a body capturing nothing.
# Anything else is left as it was: refused by name.
sub _attach_glob_bound_subs ($graphs, $mop) {
    my (%writes, %calls);
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            if ($n->operation eq 'EntryWrite') {
                my ($t) = $n->inputs->@*;
                next unless blessed($t) && $t->operation eq 'EntryDef' && ( $t->sigil // '' ) eq '&';
                push $writes{ $t->package . '::' . $t->symbol }->@*, [$n, $gname];
            }
            push $calls{ $n->name // '' }->@*, [$n, $gname]
                if $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'direct' && !defined $n->target;
        }
    }
    for my $name (sort keys %writes) {
        my @w = $writes{$name}->@*;
        next unless @w == 1;
        my ($write, $wg) = $w[0]->@*;
        my $anon = $write->inputs->[1];
        next unless blessed($anon) && $anon->operation eq 'AnonSub' && $anon->sub;
        next if grep { blessed($_) && $_->operation eq 'CellParam' } _all_graph_nodes($anon->sub->graph);
        my ($pkg, $sym) = $name =~ /\A(.*)::([^:]+)\z/;
        my $cls = $mop->for_class($pkg);
        next if $cls && grep { $_->name eq $sym } $cls->subs;
        my $after_write = sub ($call) {
            my %been;
            for (my $c = $call->control_in; blessed($c); $c = $c->can('control_in') ? $c->control_in : undef) {
                return 1 if refaddr($c) == refaddr($write);
                return 0 if $been{ refaddr($c) }++;
            }
            return 0;
        };
        my @mine = grep { $_->[1] eq $wg && $after_write->($_->[0]) } ( $calls{$name} // [] )->@*;
        # Every call of the name must be one of these: a call elsewhere (another
        # sub, before the write) may run before the glob holds the code.
        next unless @mine && @mine == ( $calls{$name} // [] )->@*;
        $_->[0]->set_target($anon->sub) for @mine;
        $anon->set_glob_bound(1);
    }
    return;
}

# _target_calls_through_named_refs($graphs, $mop): a call through `\&name` --
# an indirect Call of Ref(Constant code) -- runs that sub.
sub _target_calls_through_named_refs ($graphs, $mop) {
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'indirect';
            my ($ref) = $n->inputs->@*;
            next unless blessed($ref) && $ref->operation eq 'Ref';
            my ($code) = $ref->inputs->@*;
            next unless blessed($code) && $code->operation eq 'Constant' && ( $code->const_type // '' ) eq 'code';
            my ($pkg, $sym) = ( $code->value // '' ) =~ /\A(.*)::([^:]+)\z/ or next;
            my $cls = $mop->for_class($pkg) or next;
            my ($sub) = grep { $_->name eq $sym } $cls->subs or next;
            $n->set_target($sub);
        }
    }
    return;
}

# _attach_formats($graphs, $mop): `write` is B::SoN's direct call of the
# format's graph, `main::__FORMAT__:main::STDOUT`, which names no sub. Only
# STDOUT's format, with no top-of-page format (perl prints that first) and no
# store into $~ or $^ (which pick another format).
sub _attach_formats ($graphs, $mop) {
    my @all = map { _all_graph_nodes($graphs->{$_}) } sort keys $graphs->%*;
    return if grep {
        $_->operation eq 'EntryWrite' && do {
            my ($t) = $_->inputs->@*;
            !( blessed($t) && $t->operation eq 'EntryDef' ) || ( $t->symbol // '' ) =~ /\A[~^]\z/;
        }
    } @all;
    my %sub;
    for my $n (@all) {
        next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'direct'
            && !defined $n->target;
        my $name = $n->name // '';
        next unless $name =~ /\A\w+::__FORMAT__:main::STDOUT\z/ && $graphs->{$name}
            && !grep { blessed($_) } $n->inputs->@*;
        # A FORMAT READING A LEXICAL: B::SoN drops the program's store into it
        # (`my $lex = "mine"` printed nothing). Left refused.
        next if grep { $_->operation eq 'LexicalAccess' } _all_graph_nodes($graphs->{$name});
        $n->set_target($sub{$name} //= Chalk::MOP::Sub->new(
            name => $name, class => $mop->for_class('main'),
            graph => $graphs->{$name}, params => ['@_'], uses_args => true));
    }
    return;
}

# _attach_autoload($graphs, $mop): a direct call of a sub no one defines runs
# its package's AUTOLOAD, with $AUTOLOAD set to the full name (pvm 409). Only
# when the program can define no sub at run time -- no string eval, require or
# do FILE, no store into a glob's code slot left unbound -- or perl would call
# what that defined instead.
sub _attach_autoload ($graphs, $mop) {
    my @all = map { _all_graph_nodes($graphs->{$_}) } sort keys $graphs->%*;
    return if grep {
        my $op = $_->operation;
        ( $op eq 'Coerce' && ( $_->to_repr // '' ) eq 'Code' )
        || ( $op eq 'Call' && ( $_->dispatch_kind // '' ) eq 'builtin'
             && ( $_->name // '' ) =~ /\A(?:require|do|dofile|entereval)\z/ )
        || ( $op eq 'EntryWrite' && do {
                my ($t, $v) = $_->inputs->@[0, 1];
                !( blessed($t) && $t->operation eq 'EntryDef' )
                || ( ( $t->sigil // '' ) eq '&'
                     && !( blessed($v) && $v->operation eq 'AnonSub' && $v->glob_bound ) )
             } )
    } @all;
    # $AUTOLOAD READ OUTSIDE AUTOLOAD is not ordered after the call that stores
    # it -- B::SoN does not put that call in memory -- so such a package's calls
    # stay refused.
    my %read_outside;
    for my $gname (sort keys $graphs->%*) {
        for my $n (_all_graph_nodes($graphs->{$gname})) {
            next unless $n->operation eq 'EntryDef' && ( $n->symbol // '' ) eq 'AUTOLOAD';
            $read_outside{ $n->package } = 1 if $gname ne $n->package . '::AUTOLOAD';
        }
    }
    for my $n (@all) {
        next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'direct'
            && !defined $n->target;
        my ($pkg) = ( $n->name // '' ) =~ /\A(.*)::[^:]+\z/ or next;
        next if $read_outside{$pkg};
        my $cls = $mop->for_class($pkg) or next;
        my ($auto) = grep { $_->name eq 'AUTOLOAD' } $cls->subs or next;
        $n->set_target($auto);
        $n->set_autoloads($n->name);
    }
    return;
}

# _class_of_self_chains(\%graphs, $mop): `C->new->add(1)->add(2)` -- a
# method with no class_name whose invocant is a `class` method of C that
# returns its $self is a method of C too. B::SoN names a class only from a
# constructor (what another method returns is not its class); this is the
# one case where it is, and it is resolved to a fixpoint, link by link.
sub _class_of_self_chains ($graphs, $mop) {
    my $returns_self = sub ($m) {
        my $g = blessed($m) && $m isa Chalk::MOP::Method && $m->can('graph') ? $m->graph : undef;
        return 0 unless $g && $g->can('returns');
        my @r = grep { blessed($_) && $_->operation eq 'Return' } $g->returns->@*;
        return @r && !grep {
            my $v = $_->inputs->[0];
            !( blessed($v) && $v->operation eq 'LexicalAccess' && ( $v->symbol // '' ) eq 'self'
               && ( $v->sigil // '' ) eq '$' )
        } @r;
    };
    my $changed = 1;
    while ($changed) {
        $changed = 0;
        for my $gname (sort keys $graphs->%*) {
            for my $n (_all_graph_nodes($graphs->{$gname})) {
                next unless $n->operation eq 'Call' && ( $n->dispatch_kind // '' ) eq 'method'
                    && !defined $n->class_name && $n->can('set_class_name');
                my $inv = $n->inputs->[0];
                next unless blessed($inv) && $inv->operation eq 'Call'
                    && ( $inv->dispatch_kind // '' ) eq 'method' && defined $inv->class_name
                    && $returns_self->($inv->target);
                my $c = $inv->class_name;
                my $cls = $mop->for_class($c) or next;
                $n->set_class_name($c);
                my $m = $cls->find_method($n->name // '');
                $n->set_target($m) if $m && !defined $n->target;
                $changed = 1;
            }
        }
    }
    return;
}

# return_reading_for_want($return, $want) -> the input a callsite takes
#
# A list-returning sub carries TWO readings, because it is compiled once and
# cannot see its caller's context: perl leaves entersub's context slot empty
# for a call in last-operand position, which is the same fact that makes
# `wantarray` a runtime function.
#
#   Return inputs[0]   the LIST reading: all N values
#   Return inputs[1]   the SCALAR reading, or absent
#
# The producer has already applied the collapse rule, so the whole job here is
# picking the slot. THE RULE IS NOT "last element" AND NOT "count" -- measured
# against perl 5.42.0:
#
#   sub lit { return (10,20,30) }             my $s = lit()  -> 30
#   sub agg { my @a=(10,20,30); return @a }   my $s = agg()  ->  3
#   sub mix { my @x=(10,20); return (99,@x) } my $s = mix()  ->  2
#
# `mix` discriminates: the last ELEMENT of the flattened list is 20 where perl
# says 2. It is the comma operator's rule -- the last OPERAND read in scalar
# context, recursively -- and getting it wrong here would be a well-formed
# graph computing a wrong number.
#
# AN UNDEF $want IS A REAL STATE, NOT MISSING DATA. It means perl left the
# context slot empty (the last-operand case, whose context arrives at runtime
# from the caller's frame), so it must not be read as "scalar". The LIST
# reading is the sound default: it carries all N values, so nothing a later
# collapse needs has been discarded.
#
# A callee with only ONE reading answers every context from it -- `return @a`
# needs no second face, because the container already answers both readings
# (its scalar reading is its length).
sub return_reading_for_want ($return, $want) {
    return undef unless defined $return;

    my $list_reading = $return->value();

    return $list_reading unless defined $want && $want eq 'scalar';

    my $scalar_reading = $return->can('scalar_value')
        ? $return->scalar_value()
        : undef;

    return defined $scalar_reading ? $scalar_reading : $list_reading;
}

}

1;
