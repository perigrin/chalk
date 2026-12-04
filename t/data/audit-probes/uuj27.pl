use v5.38; use experimental 'class'; class P { field $x :param; ADJUST { $x = uc $x } method x { $x } } say P->new(x => "a")->x;
