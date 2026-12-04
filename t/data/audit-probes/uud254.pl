my $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f((1 ? $x : 0), $x = 9), "\n";
