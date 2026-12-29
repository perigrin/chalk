# a sub without a body and no AUTOLOAD
use v5.44;
package Top  { sub m { return 1 } }
package Lazy { use parent -norequire, 'Top'; sub m; }
package main;
my $got = eval { Lazy->m };
#: $got  Undef
