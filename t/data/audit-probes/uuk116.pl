my $x = 1; my $r = \$x; sub c { $$r = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(${$r}, c()), "\n";
