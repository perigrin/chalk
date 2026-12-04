use v5.38; use experimental 'class'; my $log = ""; class P { ADJUST { $log .= "a" } } P->new; say $log;
