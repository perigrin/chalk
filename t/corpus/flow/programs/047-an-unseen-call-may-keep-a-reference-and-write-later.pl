# an unseen call may keep a reference and write later
# runs: array
use v5.44;
use Unseen;
my $x = 1;
my $r = Unseen::same(\$x);
$$r = [];
#: $x  Scalar
