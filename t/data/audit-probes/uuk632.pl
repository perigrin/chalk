my $x = 1; sub id { $_[0] } sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(id($x), c()), "\n";
