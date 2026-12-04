use v5.38; sub f($a, $x //= 5, $y ||= 6) { "$a$x$y" } say f(1, undef, undef), f(1, 0, 0), f(1, 2, 3), f(1), f(1, undef);
