use v5.38; sub f($a, $b //= $a, $c ||= $b) { "$a$b$c" } say f(1), f(1, undef, 0), f(1, 2, 3), f(1, 0, 0);
