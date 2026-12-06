use strict; my %h; my $c = eval { $h{a}->m; 1 }; print exists $h{a} ? "viv" : "no", $@ ? "died" : "ok", "\n";
