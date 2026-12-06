my $x = 1; my $y = 2; print join(",", grep { ($x, $y) = ($y, $x); 1 } $x), "\n";
