my %h = (a => 1, b => 2); my %c = %h; my %d = (%h, c => 3); print join(",", map { "$_=$d{$_}" } sort keys %d), scalar(keys %c), "\n";
