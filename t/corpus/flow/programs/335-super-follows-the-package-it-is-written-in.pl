# SUPER follows the package it is written in
use v5.44;
package Top   { sub new { return bless {}, shift } sub m { return 1 } }
package Left  { use parent -norequire, 'Top'; }
package Right { use parent -norequire, 'Top'; sub m { return [] } }
package Both  { use mro 'c3'; use parent -norequire, 'Left', 'Right'; sub m { my $self = shift; return $self->SUPER::m } }
package Under { use parent -norequire, 'Both'; }
package main;
my $got = Under->new->m;
#: $got  ArrayRef
