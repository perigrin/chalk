my @a = (1, 2); sub c { unshift @a, 0; "c" } my @t; push @t, $#a, c(); print "@t\n";
