my @x = (1, 2); my $i = 0; sub c { $i = 1; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x[$i], c()), "\n";
