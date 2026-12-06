eval { die "x\n" }; my $e = $@; eval { die "y\n" }; print $e, $@;
