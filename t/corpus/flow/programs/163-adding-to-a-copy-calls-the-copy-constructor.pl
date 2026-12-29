# adding to a copy calls the copy constructor
use v5.44;
my $x = 1;
package Count { use overload '=' => sub { $x = []; bless [] }, '+=' => sub ($self, @) { return $self } }
my $o = bless [], 'Count';
my $p = $o;
$p += 1;
#~ $x  Int | ArrayRef
