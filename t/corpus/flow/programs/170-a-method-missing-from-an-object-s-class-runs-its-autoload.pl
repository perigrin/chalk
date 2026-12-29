# a method missing from an object's class runs its `AUTOLOAD`
use v5.44;
package A { sub m { 1 } }
package B { our $AUTOLOAD; sub new { bless {}, shift } sub AUTOLOAD { [] } }
my $v = B->new->m;
#: $v  ArrayRef
