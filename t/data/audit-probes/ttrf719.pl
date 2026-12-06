my $x = [1, 2]; print join(",", grep { $x->[0] = 9; 1 } $x->[0]), "\n";
