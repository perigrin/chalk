my $k = 2; for my $e (($k) x 2) { $e++ } print "$k\n"; my @a = (1); for my $e ((@a) x 2) { $e++ } print "@a\n"; my ($p, $q) = (1, 1); for my $e (($p, $q) x 2) { $e *= 2 } print "$p$q\n";
