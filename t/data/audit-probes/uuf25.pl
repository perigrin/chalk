use v5.38; sub f($x, $y = $x * 2, @r) { "$x$y" . scalar(@r) } say f(1), f(1, 5), f(1, 2, 3, 4);
