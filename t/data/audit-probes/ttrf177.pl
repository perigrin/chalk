my $x = "ab"; print join(",", grep { substr($x, 0, 1) = "z"; 1 } $x), "\n";
