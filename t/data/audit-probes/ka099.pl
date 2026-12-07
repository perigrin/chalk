my %cache; my $memo = sub { my $k = shift; $cache{$k} //= $k * 2 }; $memo->($_) for 1, 2, 1; print join(",", map { "$_$cache{$_}" } sort keys %cache), "\n";
