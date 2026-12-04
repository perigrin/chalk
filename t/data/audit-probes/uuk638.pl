my $x = 1; sub idl { @_ } sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(idl($x), c()), "\n";
