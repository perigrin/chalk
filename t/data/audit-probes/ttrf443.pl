our $x = 1; print join(",", grep { local $x = 9; 1 } $x), "\n";
