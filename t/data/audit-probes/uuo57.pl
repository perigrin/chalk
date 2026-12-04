use v5.38; use experimental 'class'; class P { my $base = 10; field $v; ADJUST { $v = $base + 1 } method v { $v } } say P->new->v;
