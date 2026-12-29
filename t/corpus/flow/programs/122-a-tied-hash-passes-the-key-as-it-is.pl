# a tied hash passes the key as it is
use v5.44;
package Keys { sub TIEHASH ($class, $n) { bless [$n] } sub FETCH ($self, $key) { return $key } }
tie my %h, 'Keys', 5;
my $got = $h{ [] };
#: $got  Scalar
