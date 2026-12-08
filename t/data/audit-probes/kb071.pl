sub g { local $@; eval { die "inner\n" }; return 5 } eval { die "outer\n" }; my $r = g(); print "$r $@";
