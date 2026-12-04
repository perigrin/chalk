my $x = \my $y; $y = 1;  sub f { join ",", map { $_ // "u" } @_ } print f($$x, $y = 9), "\n";
