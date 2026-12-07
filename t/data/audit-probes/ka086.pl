my @m = ([1, 2], [3, 4]); my $s = 0; for my $r (@m) { $s += $_ for @$r } print "$s $m[1][0] ", scalar(@{ $m[0] }), "\n";
