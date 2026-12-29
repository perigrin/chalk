# a variable read before its first write
use v5.44;
my $early = f();
my $x = 1;
sub f { return $x }
#~ $early  Undef | Int
