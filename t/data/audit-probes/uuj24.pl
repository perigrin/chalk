use v5.38; use experimental 'class'; my $t = ""; class P { field $a = do { $t .= "f"; 1 }; ADJUST { $t .= "A" } field $b = do { $t .= "g"; 2 }; } P->new; say $t;
