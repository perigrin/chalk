# nomethod stands for an operator that is not overloaded
use v5.44;
my $op = 1;
package Any { use overload nomethod => sub { $op = $_[3]; return [] } }
my $x = bless( {}, 'Any' ) + 1;
#: $x  ArrayRef
#~ $op  Str | Int
