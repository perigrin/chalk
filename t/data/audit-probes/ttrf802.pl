my $x = {k => [1]}; print join(",", grep { $x->{k}[0] = 9; 1 } @{$x->{k}}), "\n";
