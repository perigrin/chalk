use v5.38; sub f($x //= 5, $y //= $x + 1) { "$x$y" } say f(undef, undef), f(1), f(1, undef), f(undef, 2);
