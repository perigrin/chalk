my $x = "ab"; print join(",", grep { chop $x; 1 } $x), "\n";
