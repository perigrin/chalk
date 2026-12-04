my $x = "a"; my @l = (substr($x, 0, 1), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
