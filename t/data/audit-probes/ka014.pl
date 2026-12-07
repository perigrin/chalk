sub ks { my %seen = map { $_ => 1 } @_; return keys %seen } my $n = ks(qw(a b a c)); print "$n\n";
