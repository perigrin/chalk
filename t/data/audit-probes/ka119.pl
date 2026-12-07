my %g = (a => [3, 1], b => [2]); print join(";", map { "$_:" . join(",", sort { $a <=> $b } @{ $g{$_} }) } sort keys %g), "\n";
