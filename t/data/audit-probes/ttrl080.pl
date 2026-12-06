our @g = (1, 2); sub rd { "@g" } sub t { local $g[0] = 5; rd() } print t(), rd(), "\n";
