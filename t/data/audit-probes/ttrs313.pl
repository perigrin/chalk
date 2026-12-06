sub c1 { eval { die "x\n" } } my @a = c1(); print scalar(@a), "\n";
