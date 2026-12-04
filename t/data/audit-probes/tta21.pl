use v5.38; sub f($x //= 5) { $x = $x + 1; $x } say f(undef), f(1);
