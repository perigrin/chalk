my $x = "9z"; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
