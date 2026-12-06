use strict; my %h; my @c = map { $_ } @{$h{a}}; print exists $h{a} ? "viv" : "no", "\n";
