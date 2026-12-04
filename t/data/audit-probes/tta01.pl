use v5.38; sub f($x //= 5) { $x } say f(undef), f(0), f(""), f(7), f();
