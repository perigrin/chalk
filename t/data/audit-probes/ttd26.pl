use v5.38; use experimental 'class'; class P { field $x :param :reader; } say P->new(x => 3)->x;
