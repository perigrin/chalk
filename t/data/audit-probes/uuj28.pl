use v5.38; use experimental 'class'; class P { field $x :param = 1; ADJUST { return if $x > 1; $x = "small" } method x { $x } } say P->new->x, P->new(x => 5)->x;
