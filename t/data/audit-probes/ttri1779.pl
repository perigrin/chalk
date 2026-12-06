use strict; my %h; my @k = eval { keys %{$h{a}} }; print exists $h{a} ? "viv" : "no", $@ ? "died" : "ok", "\n";
