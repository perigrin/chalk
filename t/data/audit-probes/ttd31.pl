use v5.38; use experimental 'class'; class P { field @a = (1, 2); field $n = scalar @a; method n { $n } } say P->new->n;
