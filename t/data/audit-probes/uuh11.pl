use v5.38; sub g { "G" } sub f($x //= g()) { $x } say f(undef), f(0), f();
