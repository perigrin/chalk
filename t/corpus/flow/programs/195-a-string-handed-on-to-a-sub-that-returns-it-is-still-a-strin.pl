# a string handed on to a sub that returns it is still a string
use v5.44;
sub both ($n) { my $next = $n + 1; return $n }
sub twice ($n) { return both($n) }
my $r = twice('3.0');
#: $r  Str
