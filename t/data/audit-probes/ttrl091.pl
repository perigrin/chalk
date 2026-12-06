my %h = (a => 1); { delete local $h{a}; print exists $h{a} ? "e" : "n" } print $h{a}, "\n";
