my $x = 0; for my $i (1..3) { $x++; if ($x == 2) { $x = 10; redo } } print "$x\n";
