my @a = ('aXb', 'XX'); my @p; for (@a) { push @p, pos while /X/g } print "@p\n";
