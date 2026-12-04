my $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(do { my $t = 0; $x }, $x = 9), "\n";
