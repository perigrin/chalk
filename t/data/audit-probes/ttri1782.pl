use strict; my %h; my ($c) = eval { @{$h{a}}{"k"} }; print exists $h{a} ? "viv" : "no", $@ ? "died" : "ok", "\n";
