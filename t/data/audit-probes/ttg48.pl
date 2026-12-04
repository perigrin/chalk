my @n = (10, 9, 100, 1); print join(",", sort @n), " ", join(",", sort { $a <=> $b } @n), " ", join(",", sort { $b <=> $a } @n), " ", join(",", reverse sort { $a <=> $b } @n), "\n";
