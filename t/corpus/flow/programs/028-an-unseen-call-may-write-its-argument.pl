# an unseen call may write its argument
# runs: undef | array
use v5.44;
use Unseen;
my $x = 1;
Unseen::poke($x);
#: $x  Scalar
