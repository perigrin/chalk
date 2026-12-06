my $x = "0"; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
