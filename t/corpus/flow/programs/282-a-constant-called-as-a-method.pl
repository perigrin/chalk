# a constant called as a method
use v5.44;
package Shape { use constant KINDS => []; sub new { return bless {}, shift } }
my $got = Shape->new->KINDS;
#: $got  ArrayRef
