# a my sub is no method
use v5.44;
package Hidden { my sub m { return 1 } sub new { return bless {}, shift } }
package main;
my $got = eval { Hidden->new->m };
#: $got  Undef
