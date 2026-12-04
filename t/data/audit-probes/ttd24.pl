use v5.38; use experimental 'class'; my $t = 0; class P { field $x :param; method add { $t += $x } } P->new(x => $_)->add for 1..4; say $t;
