use v5.38; use experimental 'class'; class P { my @reg = (1, 2); ADJUST { push @reg, 3 } method n { scalar @reg } } say P->new->n;
