# an unseen call cannot write a variable it was never given
use v5.44;
use Unseen;
my $x = 1;
Unseen::poke(my $other);
#: $x  Int
