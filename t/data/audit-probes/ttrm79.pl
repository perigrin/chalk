my @l = (5, 3, 9); my ($lo, $hi) = (sort { $a <=> $b } @l)[0, -1]; print "$lo $hi\n";
