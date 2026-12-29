# an overloaded operator is given the value itself
use v5.44;
package Second { use overload '+' => sub ($self, $other, @) { return $other } }
sub add ($n, $o) { return $n + $o }
my $got = add('3.0', bless [], 'Second');
#~ $got  Str | Blessed[Ref[Array]]
