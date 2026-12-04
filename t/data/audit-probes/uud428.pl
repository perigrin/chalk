my $x = "a"; sub f { join ",", map { $_ // "u" } @_ } print f(lc($x), $x = 9), "\n";
