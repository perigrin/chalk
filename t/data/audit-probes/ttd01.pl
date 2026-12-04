use v5.38; use experimental 'class'; my $n = 0; class P { ADJUST { $n++ } } P->new for 1..3; say $n;
