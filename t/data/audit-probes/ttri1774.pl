use strict; my %h; my @c = grep { $_ } @{$h{a}}; print exists $h{a} ? "viv" : "no", "\n";
