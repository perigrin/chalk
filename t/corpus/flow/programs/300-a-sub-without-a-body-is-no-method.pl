# a sub without a body is no method
use v5.44;
package Lazy {
    sub m;
    our $AUTOLOAD;
    sub AUTOLOAD { return [] }
    sub DESTROY  { return }
}
package main;
my $got = Lazy->m;
#: $got  ArrayRef
