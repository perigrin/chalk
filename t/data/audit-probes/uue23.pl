my $x = 0; for (my $i = 0; $i < 5; $i++) { next if $i == 1; last if $i == 4; $x += $i } print "$x\n";
