use v5.38; use experimental 'class'; my $n = 1; class P { ADJUST { $n *= 2 } } P->new while $n < 20; say $n;
