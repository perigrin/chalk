my $x = 0; for my $i (1..3) { my $t = $x; $x = $i; $x = $t if $i == 3 } print "$x\n";
