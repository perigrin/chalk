use strict; my %h; my $r = \$h{a}{b}; print exists $h{a}{b} ? "viv" : "no", "\n";
