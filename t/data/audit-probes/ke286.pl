our @A = ('ab'); sub g { print "$A[0] " } sub h { local $A[0] = 'cd'; $A[0] =~ s/c/C/; g() } h(); g(); print "\n";
