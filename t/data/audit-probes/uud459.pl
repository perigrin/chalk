my $x = "ab"; sub c { $x = 9; "c" } my @l = (chop($x), c()); print join(",", map { $_ // "u" } @l), "\n";
