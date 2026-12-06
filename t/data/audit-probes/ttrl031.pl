$ENV{ZZ_T} = 5; $ENV{ZZ_T}++; delete $ENV{ZZ_T}; print exists $ENV{ZZ_T} ? "e" : "n", "\n";
