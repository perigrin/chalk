use v5.38; use experimental 'class'; class P { field $n = 0; method add($k = 1) { $n += $k; $self } method n { $n } } say P->new->add->add(5)->n;
