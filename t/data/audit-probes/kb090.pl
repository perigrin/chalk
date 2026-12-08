my $x = 1; my $y = 1; for (1 .. 5) { my $t = $x; $x = $y; $y = $t + $y } print "$x $y\n";
