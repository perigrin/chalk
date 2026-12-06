my @a = (1, 2); sub c { pop @a; "c" } my @t; push @t, scalar(@a), c(), scalar(@a); print "@t\n";
