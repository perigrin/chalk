# two subs that call each other
# runs: | 1
use v5.44;
sub even ($n) { return $n == 0 ? [] : odd($n - 1) }
sub odd  ($n) { return $n == 0 ? {} : even($n - 1) }
my $r = even(scalar @ARGV);
#: $r  ArrayRef | HashRef
