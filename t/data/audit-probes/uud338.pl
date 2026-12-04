my $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(eval { $x }, $x = 9), "\n";
