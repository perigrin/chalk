my @x = (1, 2); sub c { $x[1] = 9; "c" } for my $e (@x[0, 1], c()) { print "$e," } print "\n";
