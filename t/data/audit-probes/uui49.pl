my $x = 7; my @a = (1, 2, 3); for $x (@a) { last if $x == 2 } print "$x\n"; for $x (@a) { $x++ } print "$x@a\n";
