sub c1 { eval { die "x\n"; 1 } } my @a = c1(); print scalar(@a), "\n";
