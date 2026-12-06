my $x = [1, 2]; print join(",", grep { undef $x; 1 } $x), "\n";
