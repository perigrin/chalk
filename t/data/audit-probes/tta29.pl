use v5.38; sub f($x //= "") { length $x } say f(undef), f("ab"), f();
