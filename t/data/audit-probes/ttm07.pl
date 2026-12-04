my @r; local $@ = "pre"; eval { 1 }; push @r, "[$@]"; eval { die "x\n" }; { local $@; eval { die "inner\n" }; push @r, "in:" . ($@ =~ tr/\n//dr) } push @r, "out:" . ($@ =~ tr/\n//dr); print "@r\n";
