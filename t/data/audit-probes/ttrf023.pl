my $x = 1; print join(",", grep { undef($x); 1 } $x), "\n";
