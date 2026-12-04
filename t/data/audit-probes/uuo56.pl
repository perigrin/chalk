use v5.38; use experimental 'class'; class P { my $base = 10; method b { $base } } say P->new->b;
