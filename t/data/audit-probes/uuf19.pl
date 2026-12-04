use v5.38; use experimental 'class'; class P { field $x = 1; method bump { $x++ for 1..3; $x } method closure { sub { $x++ } } } my $p = P->new; $p->bump; $p->closure->(); say $p->bump;
