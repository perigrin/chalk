# ABOUTME: Chalk::IR::Analysis::Ownership: which code owns a value and which only borrows it, read from T1's graphs.
# ABOUTME: A quiet call ends no value its caller holds, so the caller may borrow across it.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Analysis;
use Chalk::Grammar::Perl::BuiltinTable ();

# A SUB IS QUIET when it stores nothing its caller could be holding: each node
# of its graph that is fixed in the control chain, or makes a memory version, is
# a quiet call, a store into a `my` of its own, or a read. (A die is fixed: a
# sub that may die is not quiet.) A call is quiet when every sub it may run is;
# one that says not which is not.
class Chalk::IR::Analysis::Ownership :isa(Chalk::IR::Analysis) {
    field $graphs :param;
    field %named;    # a sub's name without its package -> the graphs of that name (undef: one with no graph)
    field %loud;     # refaddr of a graph -> 1 where it is not quiet

    # run(\%graphs) -> the analysis. $graphs: a sub's full name => its graph, or undef where it has none here.
    sub run ( $class, $graphs, @ ) {
        my $self = $class->new( graphs => $graphs );
        $self->_find;
        return $self;
    }

    # quiet($call) -> true where it ends no value its caller holds.
    method quiet ($call) {
        return $self->_quiet_builtin($call) if $call->is_builtin;
        my $may = $self->_may_run($call);
        return 0 unless @$may;
        for my $g (@$may) { return 0 if !$g || $loud{ refaddr($g) } }
        return 1;
    }

    # (what a builtin does is BuiltinTable's to say; one it does not know may do anything)
    method _quiet_builtin ($call) {
        my $name = $call->name // return 0;
        for my $column (qw(effect_writes effect_own_handler effect_elsewhere effect_version effect_own_version)) {
            return 0 if Chalk::Grammar::Perl::BuiltinTable::fact( $name, $column );
        }
        for my $column (qw(effect_pure effect_reads effect_faults)) {
            return 1 if Chalk::Grammar::Perl::BuiltinTable::fact( $name, $column );
        }
        return 0;
    }

    # _may_run($call) -> the graphs it may run, [] where that is not known.
    method _may_run ($call) {
        my $kind = $call->dispatch_kind // '';
        if ( $kind eq 'direct' ) {
            my $sub = $call->target;
            return $sub && $sub->graph ? [ $sub->graph ] : $named{''}{ $call->name // '' } // [];
        }
        return [] if $kind ne 'method' || $named{AUTOLOAD};
        return $named{ ( $call->name // '' ) =~ s/\A.*:://r } // [];
    }

    method _find () {
        for my $name ( sort keys %$graphs ) {
            my $g = $graphs->{$name};
            push $named{ $name =~ s/\A.*:://r =~ s/@.*\z//r }->@*, $g;
            $named{''}{$name} = [$g];
        }
        my @still;    # [ a graph, the calls it makes ], of each that stores nothing itself
        for my $g ( grep { defined } values %$graphs ) {
            my $calls = $self->_calls_if_it_stores_nothing($g);
            if ($calls) { push @still, [ $g, $calls ] }
            else        { $loud{ refaddr($g) } = 1 }
        }
        # QUIET UNTIL SHOWN OTHERWISE, so that a sub that calls itself may be.
        for ( my $more = 1; $more; ) {
            $more = 0;
            my @quiet;
            for my $g (@still) {
                if ( grep { !$self->quiet($_) } $g->[1]->@* ) { $loud{ refaddr( $g->[0] ) } = 1; $more = 1 }
                else                                          { push @quiet, $g }
            }
            @still = @quiet;
        }
        return;
    }

    # _calls_if_it_stores_nothing($graph) -> its calls, or undef where a node of it
    # that is no call may end a value held elsewhere.
    method _calls_if_it_stores_nothing ($graph) {
        my @nodes = $graph->component;
        my @calls;
        my %own;    # the scalars, arrays and hashes this sub makes anew each time it runs
        for my $n (@nodes) {
            my $v = $n->inputs->[0];
            # (a `my`, or a signature's variable, which is given its parameter)
            next unless $n->operation eq 'VarDecl' && ( $n->scope // '' ) eq 'my'
                || $n->operation eq 'Assign' && blessed( $n->inputs->[1] ) && $n->inputs->[1]->operation eq 'Parameter';
            $own{ ( $v->symbol // '' ) . ' ' . ( $v->targ // '' ) } = 1 if blessed($v) && $v->operation eq 'LexicalAccess';
        }
        for my $n (@nodes) {
            next if $n->operation eq 'MemStart' || $n->operation eq 'Phi';    # (a merge of versions made elsewhere)
            next unless $n->is_fixed || $n->is_memory_version;
            # (A READ is a version where it may make a container that was not there: that ends nothing)
            next if $n->operation =~ /\A(?:Subscript|Slice|PostfixDeref|Exists)\z/;
            if ( $n->operation eq 'Assign' ) {
                my $to = $n->inputs->[0];
                next if $n->record || blessed($to) && $to->operation eq 'LexicalAccess' && !$to->shared
                    && $own{ ( $to->symbol // '' ) . ' ' . ( $to->targ // '' ) } && !defined $n->targets;
            }
            return undef unless $n->operation eq 'Call';
            push @calls, $n;
        }
        return \@calls;
    }
}

1;
