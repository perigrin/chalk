my $x = 1; my $y = 2; print join(",", map { ($x, $y) = ($y, $x); $_ // "u" } $x), "\n";
