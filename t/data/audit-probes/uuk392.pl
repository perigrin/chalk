my $x = "a"; my $w = 0; sub c { $w = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($x =~ s/a/b/r), c()), "\n";
