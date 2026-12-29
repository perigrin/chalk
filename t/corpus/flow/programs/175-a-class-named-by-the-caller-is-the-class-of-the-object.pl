# a class named by the caller is the class of the object
use v5.44;
package A { use overload '+' => sub { {} }; sub new { my $class = shift; return bless [], $class } }
my $sum = A->new + 1;
#: $sum  HashRef
