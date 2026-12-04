my $x = "a"; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($x =~ s/a/b/gr), c()), "\n";
