my %h = (a => 1, b => 2); my %i = reverse %h; my %j = reverse %i; print join(",", map { "$_=$j{$_}" } sort keys %j), "\n";
