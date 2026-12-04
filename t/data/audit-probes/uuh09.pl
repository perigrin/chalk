use v5.38; sub f($x //= "d", %o) { $x . join "", %o } say f(undef, a => 1);
