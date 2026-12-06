my @x = (2, 1); sub c { $x[1] = 9; "c" } for my $e (sort { $a <=> $b } @x, c()) { print "$e," } print "\n";
