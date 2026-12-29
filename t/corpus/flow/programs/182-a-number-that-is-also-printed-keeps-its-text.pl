# a number that is also printed keeps its text
use v5.44;
sub both ($n) { my $next = $n + 1; return "$n" }
my $text = both('3.0');
die $text if $text ne '3.0';
#: $text  Str
