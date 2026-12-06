my $x = 1; my $rx = \$x; print join(",", grep { $$rx = 9; 1 } $x), "\n";
