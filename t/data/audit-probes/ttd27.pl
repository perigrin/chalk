use v5.38; use experimental 'class'; class P { field $x :param(y) = 2; method x { $x } } say P->new(y => 3)->x, P->new->x;
