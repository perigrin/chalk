our @A = (1, 2); eval { local $A[1] = 9; print "@A\n"; die "x\n" }; print "@A\n";
