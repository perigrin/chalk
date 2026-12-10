my @p = (1, 2, 3, 4); my @o; for (my $i = 0; $i < @p; $i += 2) { push @o, $p[$i] + $p[$i + 1] } print "@o\n";
