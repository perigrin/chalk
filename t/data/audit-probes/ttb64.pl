my $f = 1; my @e; my $t = $f ? do { @e = (7, 8); "t" } : "f"; print "$t@e\n";
