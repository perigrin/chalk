my $x = 1; sub c { $x = 9; "c" } my @l = map { $$_ } \(($x += 1), c()); print join(",", map { $_ // "u" } @l), "\n";
