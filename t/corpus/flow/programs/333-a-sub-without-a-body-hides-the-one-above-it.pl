# a sub without a body hides the one above it
use v5.44;
package Top  { sub m { return 1 } our $AUTOLOAD; sub AUTOLOAD { return [] } sub DESTROY { return } }
package Lazy { use parent -norequire, 'Top'; sub m; }
package main;
my $got = Lazy->m;
#: $got  ArrayRef
