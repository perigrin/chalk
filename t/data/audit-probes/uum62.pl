for my $e ((1) x 2, 3) { print $e } print "\n"; for my $e (0, (1) x 2) { print $e } print "\n"; my @x = (4); for my $e ((1) x 2, @x) { $e++ if $e == 4 } print "@x\n";
