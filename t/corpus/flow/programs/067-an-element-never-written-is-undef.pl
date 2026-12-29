# an element never written is undef
# runs: | 1
use v5.44;
my @a = (1);
my $e = $a[scalar @ARGV];
#: $e  Int | Undef
