# an overload that only looks at its operands leaves them alone
use v5.44;
package Point { use overload '+' => sub { bless { n => $_[0]{n} + 1 } } }
my $x = 1;
my $sum = $x + 1;
$x = [];
#: $x  ArrayRef
