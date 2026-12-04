use v5.38; sub f($x //= 5) { return $x if $x > 3; "s" } say f(undef), f(1), f(9);
