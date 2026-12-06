our $x = 1; print join(",", grep { $main::x = 9; 1 } $x), "\n";
