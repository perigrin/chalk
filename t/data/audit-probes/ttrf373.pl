my $x = 1; sub st { $x = 9 } print join(",", grep { st(); 1 } $x), "\n";
