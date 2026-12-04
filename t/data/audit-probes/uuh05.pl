use v5.38; sub f($a, $x //= 5) { "$a$x" } say f(1, undef);
