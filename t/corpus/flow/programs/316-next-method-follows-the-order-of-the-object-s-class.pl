# next::method follows the order of the object's class
use v5.44;
use mro;
package Top   { sub new { my $class = shift; return bless {}, $class } sub m { return 1 } }
package Left  { use parent -norequire, 'Top'; sub m { my $self = shift; return $self->next::method } }
package Right { use parent -norequire, 'Top'; sub m { return [] } }
package Both  { use parent -norequire, 'Left', 'Right'; }
package main;
my $got = Both->new->m;
#: $got  ArrayRef
