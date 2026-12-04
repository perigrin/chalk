my $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(scalar($x), $x = 9), "\n";
