eval { die "e\n" }; my $c = 1; if ($c) { for my $i (1, 2) { my @l = ($@ =~ tr/e/E/r); print scalar(@l), "[@l]"; } } print "|\n";
