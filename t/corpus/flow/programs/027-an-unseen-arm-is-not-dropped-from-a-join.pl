# an unseen arm is not dropped from a join
# runs: array
use v5.44;
use Unseen;
my $x = @ARGV ? Unseen::value() : 1;
#: $x  Scalar
