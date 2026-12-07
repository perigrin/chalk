sub ks { my %seen = map { $_ => 1 } @_; return keys %seen } my @k = sort(ks(qw(a b a c))); print "@k ", scalar(@k), "\n";
