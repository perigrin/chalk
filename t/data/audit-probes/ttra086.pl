our @x = (1, 2); sub c { $x[1] = 9; "c" } for my $e (@x, c()) { print "$e," } print "\n";
