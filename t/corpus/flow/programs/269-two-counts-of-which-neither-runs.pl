# two counts of which neither runs
# runs: | 1 | 1 2
use v5.44;
my $n;
my ($c, $d) = @ARGV;
my $s = join '', ($c ? $n++ : '-'), ($d ? $n++ : '-');
#~ $n  Undef | Int | Inf
