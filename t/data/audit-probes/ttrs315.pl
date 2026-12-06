sub c1 { my @r = eval { die "x\n" }; @r } my @a = c1(); print scalar(@a), "\n";
