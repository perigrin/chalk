my $x = 1; print join(",", grep { $x .= "a"; 1 } $x), "\n";
