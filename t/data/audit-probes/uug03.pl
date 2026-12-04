use v5.38; sub f($x = 5) { $x // "u" } say f(), f(undef), f(0), f(3);
