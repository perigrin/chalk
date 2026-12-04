my $x = 7; L: { for $x (1..3) { last L if $x == 2 } } print "$x\n";
