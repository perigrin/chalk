# a key of a tied hash is given as it is
use v5.44;
package Echo { sub TIEHASH { bless [] } sub FETCH ($self, $key) { return $key } }
tie my %h, 'Echo';
sub look ($k) { return $h{$k} }
my $got = look([]);
#: $got  Scalar
