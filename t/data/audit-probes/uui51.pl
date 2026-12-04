my $x = 7; for $x (1..3) { redo if 0; last if $x > 1 } print "$x\n"; { for $x (4..6) { last } } print "$x\n";
