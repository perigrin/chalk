use v5.38; my @a = (1, 2); sub f($x //= scalar @a) { $x } say f(undef); push @a, 3; say f(undef), f(0);
