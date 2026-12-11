eval { die "e\n" }; my @l = ($@ =~ tr/e/E/r); print scalar(@l), "[@l]"; print "|\n";
