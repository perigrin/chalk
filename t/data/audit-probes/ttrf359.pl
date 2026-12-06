my $x = 1; print join(",", grep { sub { $x = 9 }->(); 1 } $x), "\n";
