use v5.42; no warnings;
package Q { sub n { return 7 } } sub f { my $o = bless [], "Q"; local $_ = 1; print $o->n, $o->n, "\n" } eval { f() };
