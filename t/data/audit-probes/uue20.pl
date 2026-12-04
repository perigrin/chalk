my $x = 0; OUT: for my $i (1..3) { for my $j (1..3) { next OUT if $j == 2; $x += $i * $j } } print "$x\n";
