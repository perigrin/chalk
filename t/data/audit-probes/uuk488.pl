my $x = "ab"; sub c { $x = "zzz"; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(length($x), c()), "\n";
