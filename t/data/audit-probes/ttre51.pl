use v5.38; use experimental 'class'; class P { field $v :param //= 7; method v { $v } } say P->new->v, P->new(v => undef)->v, P->new(v => 0)->v;
