use v5.38; use experimental 'class'; class P { field $x = 1; ADJUST { my $t = $x + 1; $x = $t * 2 } method x { $x } } say P->new->x;
