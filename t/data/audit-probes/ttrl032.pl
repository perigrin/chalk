eval { die "x\n" }; print $@; eval { 1 }; print length($@), "\n";
