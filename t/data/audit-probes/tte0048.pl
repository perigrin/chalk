my $x = 1; sub c { $x .= "z"; "c" } my @l = map { $$_ } \($x, c()); print join(",", map { $_ // "u" } @l), "\n";
