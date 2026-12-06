my $x = "a"; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
