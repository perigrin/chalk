use v5.38; sub f($x, %o) { $x . join ",", map { "$_$o{$_}" } sort keys %o } say f(1, a => 2, b => 3);
