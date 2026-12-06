my $x = "Zz"; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
