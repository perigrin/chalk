my $x = 1; print join(",", grep { eval { $x = 9; die "d\n" }; 1 } $x), "\n";
