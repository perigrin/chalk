my %h = (a => 3, b => 1); print join(",", map { "$_=$h{$_}" } sort keys %h), "\n";
