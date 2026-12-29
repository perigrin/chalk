# classes are looked through depth first
use v5.44;
package Top   { sub new { my $class = shift; return bless {}, $class } sub m { return 1 } }
package Left  { use parent -norequire, 'Top'; }
package Right { use parent -norequire, 'Top'; sub m { return [] } }
package Deep  { use parent -norequire, 'Left', 'Right'; }
package Wide  { use mro 'c3'; use parent -norequire, 'Left', 'Right'; }
package main;
my $deep = Deep->new->m;
#: $deep  Int
my $wide = Wide->new->m;
#: $wide  ArrayRef
