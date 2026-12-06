my @l = (a => 1, b => 2); my %inv = reverse @l; print join(",", map { "$_=$inv{$_}" } sort keys %inv), "\n";
