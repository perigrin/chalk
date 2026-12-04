use v5.38; use experimental 'class'; class P { field $n = 0; ADJUST { $n++ } ADJUST { $n += 10 } method n { $n } } say P->new->n;
