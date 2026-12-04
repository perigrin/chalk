my $x = 1; my $r = \$x; my $rr = \$r; my @l = map { $_ // "u" } $$$rr, do { $x = 9; "d" }; print join(",", @l), "\n";
