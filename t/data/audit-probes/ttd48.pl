use v5.38; use experimental 'class'; my @q = (1, 2, 3); class P { field $x = shift @q; method x { $x } } say P->new->x, P->new->x, scalar @q;
