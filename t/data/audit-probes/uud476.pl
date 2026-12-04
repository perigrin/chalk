my $x = 1; my $r = \$x; sub f { join ",", map { $_ // "u" } @_ } print f(${$r}, $$r = 9), "\n";
