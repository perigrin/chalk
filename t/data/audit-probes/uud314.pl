my $x = 1; my $z; sub f { join ",", map { $_ // "u" } @_ } print f(($z //= $x), $z = 9), "\n";
