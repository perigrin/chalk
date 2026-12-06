our $g = 1; sub rd { $g } sub t { local $g = $g + 1; rd() } print t(), t(), rd(), "\n";
