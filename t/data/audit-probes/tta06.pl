use v5.38; my $n = 0; sub f($x //= ++$n) { $x } say f(undef), f(undef), f(4), f(), $n;
