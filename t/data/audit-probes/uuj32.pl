use v5.38; use experimental 'class'; my $c = 0; class P { ADJUST { $c++ } method m { $c } } my $o = P->new; say $o->m, $c; $c = 9; say $o->m;
