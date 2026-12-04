use v5.38; use experimental 'class'; class P { field $x :param //= 5; method x { $x } } say P->new(x => undef)->x, P->new(x => 0)->x, P->new->x;
