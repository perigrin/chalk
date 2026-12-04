use v5.38; sub f($x = 1, $y //= 2) { "$x$y" } say f(), f(5), f(5, undef), f(5, 6);
