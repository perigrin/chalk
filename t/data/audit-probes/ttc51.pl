my $j = "o"; for $j (1..3) { redo if 0; last if $j == 2 } continue { } print "$j\n";
