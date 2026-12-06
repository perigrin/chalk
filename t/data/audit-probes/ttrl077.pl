our @g = (1, 2); sub rd { "@g" } sub t { local @g = (9); rd() } print t(), rd(), "\n";
