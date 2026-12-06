my $x = [1, 2]; print join(",", grep { undef $x->[0]; 1 } $x->[0]), "\n";
