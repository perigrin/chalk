our %g = (a => 1); sub rd { join ",", %g } sub t { local %g = (b => 2); rd() } print t(), rd(), "\n";
