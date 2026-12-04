use v5.38; use experimental 'class'; my $n = 0; class P { field $x :param = 1; ADJUST { $n += $x } } P->new; P->new(x => 5); say $n;
