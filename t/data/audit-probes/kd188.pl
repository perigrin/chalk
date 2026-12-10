my %g; my @e = ([a => 'b'], [a => 'c'], [b => 'c']); push @{ $g{ $_->[0] } }, $_->[1] for @e; print join(';', map { "$_:@{$g{$_}}" } sort keys %g), "\n";
