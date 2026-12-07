our %O = (k => 1); sub rd { $O{k} } sub t { local $O{k} = 2; rd() } print rd(), t(), rd(), "\n";
