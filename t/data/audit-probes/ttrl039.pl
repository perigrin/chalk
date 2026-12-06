sub t { local $@; eval { die "inner\n" }; 1 } eval { die "outer\n" }; t(); print $@;
