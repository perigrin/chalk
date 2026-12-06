my @x = (1, 2); sub c { $x[1] = 9; "c" } for my $e (grep { 1 } @x, c()) { print "$e," } print "\n";
