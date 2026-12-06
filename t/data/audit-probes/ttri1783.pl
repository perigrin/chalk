use strict; my %h; my $c = eval { join ",", @{$h{a}} }; print exists $h{a} ? "viv" : "no", $@ ? "died" : "ok", "\n";
