use v5.36; sub f($a, $b = $a * 2, @rest) { "$a $b " . scalar(@rest) } say f(1); say f(1, 5); say f(1, 5, 7, 8);
