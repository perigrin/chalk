my @r = (eval { die "x\n" }, "z"); print scalar(@r), "\n";
