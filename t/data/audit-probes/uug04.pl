use v5.38; sub f($a, $x //= $a + 1) { $x } say f(1), f(1, undef), f(1, 0);
