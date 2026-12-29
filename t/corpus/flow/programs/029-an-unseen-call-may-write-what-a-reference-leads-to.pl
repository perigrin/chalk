# an unseen call may write what a reference leads to
# runs: undef | array
use v5.44;
use Unseen;
my $x = 1;
Unseen::poke_referent(\$x);
#: $x  Scalar
