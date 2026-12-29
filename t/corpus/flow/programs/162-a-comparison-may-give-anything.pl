# a comparison may give anything
use v5.44;
package Column { use overload '==' => sub ($self, $other, $swap) { return { is => $other } } }
my $o = bless [], 'Column';
my $where = $o == 5;
#: $where  HashRef
