$ENV{ZZ_T} = "v"; print $ENV{ZZ_T}, exists $ENV{ZZ_NOPE} ? "e" : "n", "\n";
