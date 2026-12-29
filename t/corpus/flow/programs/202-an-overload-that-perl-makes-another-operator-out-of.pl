# an overload that perl makes another operator out of
use v5.44;
package C { our $seen; use overload '<=>' => sub ($self, $other, @) { $seen = $other; 0 } }
sub same ($n, $o) { return $n == $o }
my $is = same('3.0', bless [], 'C');
#~ $C::seen  Undef | Str | Blessed[Ref[Array]]
