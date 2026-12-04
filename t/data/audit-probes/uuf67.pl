my @a = (0) x 3; for my $e (@a) { $e++ } print "@a\n"; for my $e ((0) x 3) { print $e } print "\n"; for my $e (("a", "b") x 2) { print $e } print "\n";
