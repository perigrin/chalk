our %g = (a => 1); sub rd { $g{a} } sub t { local $g{a} = 5; rd() } print t(), rd(), "\n";
