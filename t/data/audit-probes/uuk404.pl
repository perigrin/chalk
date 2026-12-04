my $x = "a"; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(lc($x =~ s/a/B/r), c()), "\n";
