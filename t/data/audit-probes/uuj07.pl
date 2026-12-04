use v5.38; use experimental 'class'; my $log = ""; class P { field $x = do { $log .= "f"; 1 }; method x { $x } } P->new; P->new; say $log;
