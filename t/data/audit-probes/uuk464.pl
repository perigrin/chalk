my $x = "ab"; sub c { $x = "zz"; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(substr($x, 0, 1), c()), "\n";
