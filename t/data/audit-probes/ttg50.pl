my @n = (3, -1, 2.5, "10", "1e1", 0); print join(",", sort { $a <=> $b } @n), " ", join(",", sort @n), "\n";
