use v5.38; use experimental 'class'; my $n = 0; class P { field $x :param; ADJUST { $x *= 2; $n = $x } method x { $x } } say P->new(x => 4)->x, $n;
