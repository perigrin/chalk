my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } for my $e (map { @$_ } @x, c()) { print "$e," } print "\n";
