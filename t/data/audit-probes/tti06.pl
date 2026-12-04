my $s = ""; A: for my $i (1..2) { B: for my $j (1..2) { C: for my $k (1..2) { next B if $k == 2; last A if $i == 2; $s .= "$i$j$k " } } } print "$s\n";
