my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } my @l = map { $$_ } \($x, c()); print join(",", map { $_ // "u" } @l), "\n";
