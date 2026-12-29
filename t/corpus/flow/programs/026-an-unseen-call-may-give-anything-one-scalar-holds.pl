# an unseen call may give anything one scalar holds
# runs: int | undef | array | glob
use v5.44;
use Unseen;
my $x = Unseen::value();
#: $x  Scalar
