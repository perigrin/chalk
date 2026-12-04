use v5.38; sub f($x //= 5, %o) { $x . join ",", map { "$_$o{$_}" } sort keys %o } say f(undef, a => 1), f(2, b => 3);
