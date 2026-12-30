# ABOUTME: A fold of `$a[0] // X` holds for the element as it is, not as the array was written: a store counts.
# ABOUTME: Real programs, typed by the flow analysis; one that may be undef by a store keeps its merge.
use 5.42.0;
use utf8;
use Test::More;
use lib 't/lib';
use Chalk::Test::FlowCase qw(wire_of);
use Chalk::Bootstrap::Optimizer::DefinedOrFold;
use Chalk::IR::Loader;

# folded($program) -> what it prints once the pass has run.
sub folded ($program) {
    my $graph = Chalk::IR::Loader->load( wire_of($program) )->{'main::__PROGRAM__'};
    Chalk::Bootstrap::Optimizer::DefinedOrFold->new->run($graph);
    my ($print) = grep { $_->operation eq 'Print' } $graph->nodes->@*;
    my ($what)  = grep { blessed($_) && $_->operation ne 'Constant' || $_->value ne 'STDOUT' } $print->inputs->@*;
    $what = $what->inputs->[0] while $what->operation eq 'Coerce';
    return $what->operation;
}

is folded('my @a = (1, 2); print $a[0] // 5;'), 'Subscript', 'an element that is there: no other way';
is folded('my @a = (1, 2); print $a[7] // 5;'), 'Constant', 'one that is not: the other value';
is folded('my @a = (1, 2); $a[0] = 99; print $a[0] // 5;'), 'Subscript', 'after a store the read itself, not what the array was written with';
is folded('my @a = (1, 2); $a[0] = undef if @ARGV; print $a[0] // 5;'), 'DefinedOr', 'one that a store may have made undef keeps both';
is folded('my @a = (1, 2); push @a, 3 if @ARGV; print $a[2] // 5;'), 'DefinedOr', 'and one that a push may have made';

done_testing;
