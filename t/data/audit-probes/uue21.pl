my $x = 0; OUT: for my $i (1..3) { for my $j (1..3) { last OUT if $i == 2; $x += $j } } print "$x\n";
