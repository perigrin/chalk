use strict; my %h; delete $h{a}{b}; print exists $h{a} ? "viv" : "no", "\n";
