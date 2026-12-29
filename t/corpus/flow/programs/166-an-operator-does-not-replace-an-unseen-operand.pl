# an operator does not replace an unseen operand
# runs: int | object
use v5.44;
use Unseen;
my $n = Unseen::value();
my $sum = $n + 1;
$n = [];
#: $n  ArrayRef
