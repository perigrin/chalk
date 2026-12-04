use v5.38; sub f($x, $=, $z = "d") { "$x$z" } say f(1), f(1, 2), f(1, 2, 3);
