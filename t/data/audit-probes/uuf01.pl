use v5.38; use experimental 'class'; class P { field $x :param; field $y = 2; method sum { $x + $y } } say P->new(x => 1)->sum;
