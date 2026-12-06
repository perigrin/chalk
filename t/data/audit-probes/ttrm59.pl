my @a = (3, 1, 2); print join(",", sort { $a <=> $b } @a, 0), "\n";
