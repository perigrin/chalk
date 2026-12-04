my $x = "ab"; sub c { $x = "CD"; "c" } my @l = map { $$_ } \(lc($x), c()); print join(",", map { $_ // "u" } @l), "\n";
