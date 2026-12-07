use v5.36; sub g($x, %o) { join ",", $x, map { "$_=$o{$_}" } sort keys %o } say g(1, b => 2, a => 3);
