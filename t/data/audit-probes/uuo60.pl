use v5.38; use experimental 'class'; my $top = 5; class P { field $v; ADJUST { $v = $top } method v { $v } } say P->new->v;
