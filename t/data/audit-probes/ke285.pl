our @A = (1, 2, 3); sub g { print "@A|" } sub h { local @A[0, 1] = (8, 9); g(); $A[0]++; g() } h(); g(); print "\n";
