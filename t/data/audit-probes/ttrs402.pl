my @a = (1, 2); sub c { push @a, 9; "c" } my @t; push @t, @a, c(); print "@t\n";
