my $x = 1; my $z = 0; sub f { join ",", map { $_ // "u" } @_ } print f(($z ? 0 : $x), $x = 9), "\n";
