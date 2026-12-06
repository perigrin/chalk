my $x = !1; my @l = ($x++, $x++, $x); print join(",", map { $_ // "u" } @l), "\n";
