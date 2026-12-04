my @q = ([1, 2], [3, 4]); my $c = 0; while (my ($a1, $b1) = @{ shift(@q) // [] }) { $c += $a1 * $b1 } print "$c\n";
