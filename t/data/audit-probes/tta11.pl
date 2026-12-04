use v5.38; sub f($x = 5) { $x // "u" } say f(undef), f(), f(0);
