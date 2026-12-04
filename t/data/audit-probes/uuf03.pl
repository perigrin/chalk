use v5.38; use experimental 'class'; class P { field $x :param = 3; field @l; ADJUST { push @l, $x, $x } method n { scalar @l } } say P->new->n;
