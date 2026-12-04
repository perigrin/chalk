my $x = "a"; my @l = (lc($x), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
