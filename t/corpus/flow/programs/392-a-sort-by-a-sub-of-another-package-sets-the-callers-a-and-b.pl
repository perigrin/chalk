# a sort by a sub of another package sets the callers a and b
use v5.44;
my $got = [];
package Other;
sub by { $got = $a; return 0 }
package main;
my @s = sort Other::by 1, 2;
#~ $got  Undef | ArrayRef
