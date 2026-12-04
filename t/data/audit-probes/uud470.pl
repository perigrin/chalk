my $x = 1; my $r = \$x; sub f { join ",", map { $_ // "u" } @_ } print f($x, $$r = 9), "\n";
