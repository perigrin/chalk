use v5.38; sub f($x, $y //= 7, $z ||= 8) { "$x$y$z" } say f(1, undef, 0), f(1, 2, 3);
