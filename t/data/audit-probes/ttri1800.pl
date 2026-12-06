use strict; my %h; { local $h{a} = 1 } print exists $h{a} ? "e" : "n", "\n";
