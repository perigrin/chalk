my $x = "inf"; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
