our $x = 1; print join(",", grep { local $x; 1 } $x), "\n";
