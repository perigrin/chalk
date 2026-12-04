my ($i, $j) = ("p", "q"); for $i (1..2) { for $j (1..2) { last if $j == 1 } last } print "$i$j\n";
