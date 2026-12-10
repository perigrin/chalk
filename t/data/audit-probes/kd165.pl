our %h = (a => 1); sub g { local $h{new} = 5; print exists $h{new} ? 1 : 0 } g(); print exists $h{new} ? 1 : 0, "\n";
