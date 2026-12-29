# a word that is negated in a sub is still a word
use v5.44;
sub neg ($n) { return -$n }
my $flag = neg('abc');
#: $flag  Str
