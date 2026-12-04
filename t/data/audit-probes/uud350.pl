my $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(do { if (1) { $x } }, $x = 9), "\n";
