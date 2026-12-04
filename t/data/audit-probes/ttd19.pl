use v5.38; use experimental 'class'; my $log = ""; class P { ADJUST { $log .= "a" } method m { $log .= "m" } } my $o = P->new; $o->m; say $log;
