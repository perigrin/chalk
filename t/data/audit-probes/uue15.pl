my $s = 0; my $p = 0; for my $i (1..4) { my $q = $p; $p = $i; $s += $q } print "$s$p\n";
