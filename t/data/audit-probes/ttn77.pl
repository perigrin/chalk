my $x = 1; my $y = 5; print join(",", $x, (($x, $y) = ($y, $x))), "\n";
