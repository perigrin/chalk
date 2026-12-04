my ($lo, $hi) = (2, 5); my $s = ""; for my $i ($lo..$hi) { $s .= $i } for my $i ($hi..$lo) { $s .= "never" } my @r = ($lo..$hi); my @e = (5..2); print "$s ", scalar(@r), scalar(@e), "\n";
