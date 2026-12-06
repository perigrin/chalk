my $x = 1; print join(",", grep { for my $e ($x) { $e = 9 }; 1 } $x), "\n";
