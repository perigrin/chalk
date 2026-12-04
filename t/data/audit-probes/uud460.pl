my $x = "ab"; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(chop($x), c()), "\n";
