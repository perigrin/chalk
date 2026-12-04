use v5.38; use experimental 'class'; my $n = 0; class P { ADJUST { $n++ } ADJUST { $n += 10 } } P->new; say $n;
