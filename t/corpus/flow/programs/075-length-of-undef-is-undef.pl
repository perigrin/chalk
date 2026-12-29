# length of undef is undef
# runs: | a
use v5.44;
my $x = @ARGV ? 'abc' : undef;
my $n = length $x;
#: $n  Int | Undef
