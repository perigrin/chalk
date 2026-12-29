# an eval that dies keeps what it wrote
# runs: | 1
use v5.44;
my $x = 1;
eval { die "first\n" if @ARGV; $x = []; die "then\n" };
#: $x  Int | ArrayRef
