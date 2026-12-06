our $g = 1; sub rd { $g } sub t { local $g = 2; rd() } print t(), rd(), "\n";
