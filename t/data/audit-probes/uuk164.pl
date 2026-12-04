my @x = (1); my $r = \@x; sub c { $x[0] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($r->[0], c()), "\n";
