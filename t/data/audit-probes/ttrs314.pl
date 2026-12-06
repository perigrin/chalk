sub c1 { eval { die "x\n" }; } my @a = (c1(), "z"); print scalar(@a), "\n";
