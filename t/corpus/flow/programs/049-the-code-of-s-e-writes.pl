# the code of s///e writes
# runs: a | b
use v5.44;
my $x = 1;
(my $s = $ARGV[0]) =~ s/a/$x = []; 'b'/e;
#: $x  Int | ArrayRef
#~ $s  Str | Undef
