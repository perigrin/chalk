# a pop when the length is not known
# runs: | 1
use v5.44;
my @a = (1);
push @a, [] if @ARGV;
my $last = pop @a;
#: $last  Int | ArrayRef
my ($left) = @a;
#: $left  Int | Undef
