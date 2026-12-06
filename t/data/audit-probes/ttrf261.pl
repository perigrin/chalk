my $x = "ab"; print join(",", grep { pos($x) = 1; 1 } $x), "\n";
