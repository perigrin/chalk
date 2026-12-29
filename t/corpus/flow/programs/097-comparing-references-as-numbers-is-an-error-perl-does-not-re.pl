# comparing references as numbers is an error perl does not report
use v5.44;
my $r = [];
#! $r  Num
my $same = $r == $r;
#~ $same  True | False
