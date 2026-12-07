use v5.38; use experimental 'class'; class D { field $n :param //= 7; method n { $n } } say D->new->n, D->new(n => undef)->n, D->new(n => 1)->n;
