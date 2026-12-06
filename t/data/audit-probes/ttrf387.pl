my $x = 1; sub st { undef $x } print join(",", grep { st(); 1 } $x), "\n";
