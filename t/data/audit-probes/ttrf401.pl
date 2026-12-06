my $x = 1; sub st { $_[0] = 9 } print join(",", grep { st($x); 1 } $x), "\n";
