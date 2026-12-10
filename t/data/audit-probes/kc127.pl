my @a = (1, 2, 3, 4); my $i = 0; while ($i < @a) { if ($a[$i] % 2) { splice(@a, $i, 1) } else { $i++ } } print "@a\n";
