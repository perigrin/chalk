use v5.38; sub f($x //= undef) { defined $x ? "d" : "u" } say f(), f(undef), f(1);
