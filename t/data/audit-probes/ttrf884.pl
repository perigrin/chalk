my $x = 1; print join(",", grep { $x = $x + 1 for 1 .. 3; 1 } $x), "\n";
