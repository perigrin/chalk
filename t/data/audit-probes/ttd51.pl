use v5.38; use experimental 'class'; my $n = 0; sub mk { P->new } class P { ADJUST { $n++ } } mk(); mk(); say $n;
