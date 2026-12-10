my %idx; my $n = 0; my @k = map { $idx{$_} //= $n++ } qw(p q p r q); print "@k $n\n";
