my $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(do { $x if 1 }, $x = 9), "\n";
