my $x = 1; sub c { $x .= "z"; "c" } my @l = reverse($x, c()); print join(",", map { $_ // "u" } @l), "\n";
