use v5.38; use experimental 'class'; my $n = 10; class P { field $v = $n * 2; method v { $v } } say P->new->v; $n = 20; say P->new->v;
