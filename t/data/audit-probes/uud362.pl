my $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(do { unless (0) { $x } else { 0 } }, $x = 9), "\n";
