my $x = "a\n"; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(chomp($x), c()), "\n";
