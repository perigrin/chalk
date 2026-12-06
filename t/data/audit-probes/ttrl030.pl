{ local $ENV{ZZ_T} = "v"; print $ENV{ZZ_T} } print defined $ENV{ZZ_T} ? "d" : "u", "\n";
