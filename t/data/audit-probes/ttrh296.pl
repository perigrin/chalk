my $x = "0x10"; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
