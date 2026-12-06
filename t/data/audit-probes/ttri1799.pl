use strict; my %h; local $h{a}; print exists $h{a} ? "e" : "n", "\n";
