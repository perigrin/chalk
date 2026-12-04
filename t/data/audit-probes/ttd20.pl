use v5.38; use experimental 'class'; my $log = ""; class P { ADJUST { $log .= "a" if 1 } } P->new; P->new; say length $log;
