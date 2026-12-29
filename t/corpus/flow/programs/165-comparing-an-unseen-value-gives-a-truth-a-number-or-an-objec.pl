# comparing an unseen value gives a truth, a number or an object
# runs: int | object
use v5.44;
use Unseen;
my $n = Unseen::value();
my $same = $n == 7;
#~ $same  True | False | Int | Blessed[Ref]
