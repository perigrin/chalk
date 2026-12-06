use v5.38; use experimental 'class'; class P { field $n :param = 0; method n { $n } method next { __CLASS__->new(n => $n + 1) } } say P->new->next->next->n;
