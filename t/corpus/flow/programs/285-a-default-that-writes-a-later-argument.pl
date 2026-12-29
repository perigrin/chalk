# a default that writes a later argument
use v5.44;
my $x = 1;
sub second { my $p = shift // ($x = []); my $q = shift; return $q }
my $got = second(undef, $x);
#~ $got  Undef | Int | ArrayRef
