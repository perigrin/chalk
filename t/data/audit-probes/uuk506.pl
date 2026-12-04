my $x = 1; sub c { undef $x; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(defined($x), c()), "\n";
