my $f = 1; my @d = map { 0 } 1..2 if $f; print "@d\n"; my @e = (0, 0) if $f; print "@e\n"; my @g = ((0) x 2) if $f; print "@g\n";
