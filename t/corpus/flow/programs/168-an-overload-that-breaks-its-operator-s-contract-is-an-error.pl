# an overload that breaks its operator's contract is an error perl does not report
use v5.44;
package Money { use overload '+' => sub { 'nope' } }
my $sum = bless({}, 'Money') + 1;
#! $sum  Num | Inf | NaN | Blessed[Ref]
#: $sum  Str
