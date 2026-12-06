my $x = "a"; sub c { $x = "z"; "c" } my @l = (reverse($x), c()); print join(",", map { $_ // "u" } @l), "\n";
