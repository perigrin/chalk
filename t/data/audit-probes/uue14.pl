my $s = 0; my $i = 0; while (1) { $i++; next if $i == 2; last if $i > 4; $s += $i } print "$s $i\n";
