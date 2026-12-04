my $x = "a"; sub f { join ",", map { $_ // "u" } @_ } print f(substr($x, 0, 1), $x = 9), "\n";
