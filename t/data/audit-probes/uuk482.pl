my $x = "ab"; sub c { $x = "zz"; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(split(//, $x), c()), "\n";
