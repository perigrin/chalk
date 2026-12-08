my %h = (a => 1); my %g = (b => 2); my %m = (%h, %g, a => 3); print join(',', map { "$_$m{$_}" } sort keys %m), "\n";
