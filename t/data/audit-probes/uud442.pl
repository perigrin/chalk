my $x = "a"; sub c { $x = "zz"; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(substr($x, 0), c()), "\n";
