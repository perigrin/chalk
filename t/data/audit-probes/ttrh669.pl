my $r = \my $x; sub f { join ",", map { $_ // "u" } @_ } print f($$r++, $$r++), "\n";
