my $x = 1; print join(",", grep { $x **= 2; $x <<= 1; 1 } $x), "\n";
