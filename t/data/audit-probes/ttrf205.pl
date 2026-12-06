my $x = 1; print join(",", grep { $x ||= 9; $x &&= 8; 1 } $x), "\n";
