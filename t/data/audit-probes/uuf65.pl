my @e; for my $v (0, 1, "", "0", undef, "a", "0.0", "00", " ", []) { push @e, $v ? "t" : "f" } print "@e\n"; my @d = map { defined $_ ? "d" : "u" } (0, undef, "", ()); print "@d\n";
