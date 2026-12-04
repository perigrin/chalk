use v5.38; use experimental 'class'; my $top = 5; class P { ADJUST { $top = 7 } } P->new; say $top;
