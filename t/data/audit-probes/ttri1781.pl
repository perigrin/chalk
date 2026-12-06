use strict; my %h; my ($c) = eval { @{$h{a}}[0] }; print exists $h{a} ? "viv" : "no", $@ ? "died" : "ok", "\n";
