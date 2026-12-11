eval { die "e\n" }; my $i = 0; while ($i++ < 2) { my @l = ($@ =~ tr/e/E/r); print scalar(@l), "[@l]"; } print "|\n";
