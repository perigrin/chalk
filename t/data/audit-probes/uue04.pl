my $x = 5; while ($x > 0) { $x -= 2; next if $x == 3; last if $x < 2 } print "$x\n";
