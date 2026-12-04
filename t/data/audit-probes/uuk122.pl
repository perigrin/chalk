my $x = 1; my $r = \$x; my $rr = \$r; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($$$rr, c()), "\n";
