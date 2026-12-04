use v5.38; use experimental 'class'; class P { field $x; ADJUST { $x = 5 } ADJUST { $x *= 2 } method x { $x } } say P->new->x;
