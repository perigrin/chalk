sub e0 { () } my @a = (1 ? e0() : "n"); my @b = (0 ? "n" : e0()); print scalar(@a), scalar(@b), "\n";
