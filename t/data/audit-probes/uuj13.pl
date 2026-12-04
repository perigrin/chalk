use v5.38; use experimental 'class'; class P { my $k = "K"; method k { $k } } say P->new->k;
