use v5.38; use experimental 'class'; my $n = 0; class P { field $a = $n++; field $b = $n++; method ab { "$a$b" } } say P->new->ab, P->new->ab, $n;
