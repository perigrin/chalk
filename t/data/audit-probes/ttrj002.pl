my %h = (a => 1, b => 2); my %inv = reverse(%h, c => 3); print join(",", map { "$_=$inv{$_}" } sort keys %inv), "\n";
