our %h = (a => { b => 1 }); sub g { local $h{a}{b} = 2; print $h{a}{b} } g(); print " $h{a}{b}\n";
