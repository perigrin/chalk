use v5.38; use experimental 'class'; class P { my $next = 1; sub peek { $next } method bump { $next++ } } P->new->bump; say P::peek();
