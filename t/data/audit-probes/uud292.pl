my $x = 1; my $z; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(($z // $x), c()), "\n";
