# a sub has a result for each context
use v5.44;
sub f { return ( [], 5 ) }
f();
my $one = f();
#: $one  Int
my ($first) = f();
#: $first  ArrayRef
