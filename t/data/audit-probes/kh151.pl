eval { die "e\n" }; my $c = 1; for my $i (1, 2) { if ($c) { my @l = ($@ =~ tr/e/E/r); print scalar(@l), "[@l]"; } } print "|\n";
