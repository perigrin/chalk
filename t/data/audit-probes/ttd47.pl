use v5.38; use experimental 'class'; my $n = 0; class P { field $x = do { $n++; 5 }; method x { $x } } say P->new->x, P->new->x, $n;
