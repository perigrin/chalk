my $r = eval { local $@; die "x\n"; 1 }; print defined $r ? "r" : "u", "[$@]";
