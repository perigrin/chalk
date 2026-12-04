use v5.38; use experimental 'class'; class P { field $x :param; field $y = $x + 1; field $z = $y * 2; method all { "$x$y$z" } } say P->new(x => 1)->all;
