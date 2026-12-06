my $x = 1; my $y = 2; my @l = map { ($x, $y) = ($y, $x); $_ } $x, $y; print "@l\n";
