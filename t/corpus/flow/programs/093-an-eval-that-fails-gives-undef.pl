# an eval that fails gives undef
# runs: | 1
use v5.44;
my $x = eval { die "out\n" if @ARGV; 1 };
#: $x  Int | Undef
