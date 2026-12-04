my $x = "ab"; sub c { $x = "zz"; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($x =~ /(a)/), c()), "\n";
