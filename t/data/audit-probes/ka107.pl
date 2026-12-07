my $r = do { local $@; eval { die "x\n" }; $@ }; print "[$r][", $@, "]\n";
