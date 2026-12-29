# an overloaded operator is a call
# runs: | 1
use v5.44;
my $x = 1;
package Adds { use overload '+' => sub { $x = []; return {} } }
my $sum = (@ARGV ? 1 : bless [], 'Adds') + 1;
#: $x  Int | ArrayRef
#~ $sum  Int | Inf | HashRef
