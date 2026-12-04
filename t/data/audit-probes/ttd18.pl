use v5.38; use experimental 'class'; my $n = 5; class P { field $v = $n; ADJUST { $n = 6 } method v { $v } } say P->new->v, $n, P->new->v;
