my $x = "1e2"; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
