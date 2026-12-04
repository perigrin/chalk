my @a = (1..5); my ($s, $p) = (0, 1); ($s += $_, $p *= $_) for @a; my $e = 0; $_ % 2 or $e++ for @a; print "$s $p $e\n";
