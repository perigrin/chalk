use strict; my %h; my $c = eval { $h{a}->(); 1 }; print exists $h{a} ? "viv" : "no", $@ ? "died" : "ok", "\n";
