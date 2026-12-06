my @a = (1, 2); sub c { shift @a; "c" } my @t = (scalar(@a), c()); print "@t\n";
