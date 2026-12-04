my $x = "ab"; my @l = (chop($x), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
