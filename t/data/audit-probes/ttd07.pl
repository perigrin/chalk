use v5.38; use experimental 'class'; class P { my $count = 0; ADJUST { $count++ } sub count { $count } } P->new; P->new; say P::count();
