use v5.38; use experimental 'class'; class P { method m($x //= 5) { $x } } my $o = P->new; say $o->m(undef), $o->m(3), $o->m;
