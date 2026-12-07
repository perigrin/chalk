our @A = (1, 2); sub n { scalar @A } sub t { local @A = (1); n() } print n(), t(), n(), "\n";
