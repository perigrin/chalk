use v5.38; sub f($x //= 5) { defined $x ? "d$x" : "u" } say f(undef), f(), f("");
