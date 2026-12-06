my $x = 1; my @l = map { my $y = $_; $x += $y; $x } 1 .. 3; print "@l\n";
