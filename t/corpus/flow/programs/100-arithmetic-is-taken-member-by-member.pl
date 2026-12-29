# arithmetic is taken member by member
# runs: | 1
use v5.44;
my $x = @ARGV ? 1 : undef;
no warnings 'uninitialized';
my $sum = $x + 1;
#~ $sum  Int | Inf
