# a call gives a list by position, and a scalar by its own rule
use v5.44;
sub f { return (1, undef) }
my @r = f();
#: @r  List[Int, Undef]
my ($first) = f();
#: $first  Int
my $scalar = f();
#: $scalar  Undef
my ($p, $q, $past) = f();
#: $past  Undef
