my $f = 1; local our @g = (7, 8) if $f; print "@g\n";
