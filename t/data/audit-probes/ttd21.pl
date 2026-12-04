use v5.38; use experimental 'class'; my $log = ""; class P { ADJUST { for my $i (1..2) { $log .= $i } } } P->new; say $log;
