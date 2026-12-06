use strict; my %h; my $r = \$h{a}; print exists $h{a} ? "viv" : "no", "\n";
