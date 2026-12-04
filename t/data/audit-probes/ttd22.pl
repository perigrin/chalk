use v5.38; use experimental 'class'; my $log = ""; class P { field @items; ADJUST { push @items, 1, 2; $log = "@items" } } P->new; say $log;
