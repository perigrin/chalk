# code that cannot be read may write what it is given
use v5.44;
use Unseen;
my $x = 1;
#: $x  Int
Unseen::poke($x);
#: $x  Scalar
