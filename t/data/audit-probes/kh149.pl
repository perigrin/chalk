eval { die "e\n" }; my $c = 1; if ($c) { my @l = ($@ =~ tr/e/E/r); print scalar(@l), "[@l]"; } print "|\n";
