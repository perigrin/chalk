my ($x, $y) = (1, 2); my $c = 1; sub set { $_[0] = 9 } set($c ? $x : $y); print "$x $y\n";
