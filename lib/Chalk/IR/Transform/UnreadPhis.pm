# ABOUTME: T1 -- removes the value Phis no live node reads, so no backend makes a merge
# ABOUTME: of values nothing uses (a try/catch statement's value, a dead loop variable).
use 5.42.0;
use utf8;
use experimental 'class';


class Chalk::IR::Transform::UnreadPhis {
    # How many Phis the last run() removed.
    field $removed :reader = 0;

    # run($graph) -> $graph
    #
    # A VALUE PHI IS LIVE when a node of the graph's component that is
    # no Phi reads it, a live Phi does, or anything names it a consumer. The
    # component walks back from what the graph holds, so it never holds a Phi
    # nothing reads; a backend found one anyway through its Region's consumers
    # and made it -- a try/catch statement's value, the try arm's last
    # statement, refused as a value read past the eval's end though nothing
    # read it (stevan/curly brainfuck.pl). A dead one is unlinked: from its
    # Region's consumers and from each input's. Memory Phis are versions, and stay.
    method run ($graph) {
        $removed = 0;
        my @nodes = $graph->component;
        my %in_graph = map { refaddr($_) => 1 } @nodes;
        my @phis = grep { $_->operation eq 'Phi' && !$_->memory } map {
            my $r = $_;
            grep { blessed($_) && $_->operation eq 'Phi' && blessed( $_->region ) && refaddr( $_->region ) == refaddr($r) }
                ( $r->consumers // [] )->@*
        } grep { $_->operation =~ /\A(?:Region|Loop)\z/ } @nodes;
        return $graph unless @phis;
        my %live;
        my @q = grep { blessed($_) && $_->operation eq 'Phi' }
                map  { $_->inputs->@* } grep { $_->operation ne 'Phi' } @nodes;
        while ( defined( my $p = shift @q ) ) {
            next if $live{ refaddr($p) }++;
            push @q, grep { blessed($_) && $_->operation eq 'Phi' } $p->inputs->@*;
        }
        my %seen;
        for my $p ( grep { !$seen{ refaddr($_) }++ } @phis ) {
            next if $live{ refaddr($p) } || $in_graph{ refaddr($p) } || ( $p->consumers // [] )->@*;
            $_->remove_consumer($p) for grep { blessed($_) } $p->region, $p->inputs->@*;
            $removed++;
        }
        return $graph;
    }
}

1;
