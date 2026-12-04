use v5.38; use experimental 'class'; class P { my $k = "K"; field $v = $k . "v"; method v { $v } } say P->new->v;
