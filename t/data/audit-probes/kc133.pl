our %G = (a => 1, b => 2); sub sz { scalar keys %G } { delete local $G{a}; print sz(), " "; } print sz(), "\n";
