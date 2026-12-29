# minus keeps a string a string
# runs: | a
use v5.44;
my $x = @ARGV ? 'abc' : 5;
my $y = -$x;
#: $y  Str
