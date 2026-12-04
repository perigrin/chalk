use v5.38; use experimental 'class'; class P { my $n = 5; ADJUST { $n++ } sub n { $n } } P->new; say P::n();
