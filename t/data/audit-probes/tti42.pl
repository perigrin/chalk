my $found; for my $i (1..5) { for my $j (1..5) { if ($i * $j == 12) { $found = "$i*$j"; last } } last if $found } print "$found\n";
