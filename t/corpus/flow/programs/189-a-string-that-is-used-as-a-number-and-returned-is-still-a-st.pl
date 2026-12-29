# a string that is used as a number and returned is still a string
use v5.44;
sub both ($n) { my $next = $n + 1; return $n }
my $r = both('3.0');
#: $r  Str
