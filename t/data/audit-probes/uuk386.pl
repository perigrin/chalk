my $x = "a"; sub c { my $q = 1; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($x =~ s/a/b/r), c()), "\n";
