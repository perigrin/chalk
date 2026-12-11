eval { die "e\n" }; my @o = map { my @l = ($@ =~ tr/e/E/r); print scalar(@l), "[@l]"; 0 } 1, 2; print "|\n";
