my @q = (1, 2, 3); my $c = 0; while (my ($h) = splice(@q, 0, 1)) { $c += $h } print "$c\n";
