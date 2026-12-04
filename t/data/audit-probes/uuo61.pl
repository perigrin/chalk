use v5.38; use experimental 'class'; my $top = 5; class P { field $v = $top; method v { $v } } $top = 6; say P->new->v;
