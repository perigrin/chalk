my $x = "a\n"; sub c { $x = 9; "c" } my @l = (chomp($x), c()); print join(",", map { $_ // "u" } @l), "\n";
