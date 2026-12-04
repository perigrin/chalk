use v5.38; sub f($x //= "d", @r) { $x . scalar @r } say f(undef, 1, 2), f("v");
