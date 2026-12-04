my $j = "o"; my $k = "p"; for $j (1..2) { for $k (1..2) { last if $k == 1 } last } print "$j$k\n";
