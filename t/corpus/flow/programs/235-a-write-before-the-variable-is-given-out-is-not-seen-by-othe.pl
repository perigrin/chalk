# a write before the variable is given out is not seen by others
use v5.44;
use Unseen;
my $x = [];
my $y = Unseen::value('int');
#: $x  ArrayRef
Unseen::poke($x);
$x = 1;
#: $x  Int
my $z = Unseen::value('int');
#: $x  Scalar
