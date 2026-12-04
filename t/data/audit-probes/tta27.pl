use v5.38; sub f($, $x //= 5) { $x } say f(1, undef), f(1), f(1, 2);
