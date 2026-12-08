my @a = (5, 3, 9); my ($m, $mi) = ($a[0], 0); for my $i (1 .. $#a) { ($m, $mi) = ($a[$i], $i) if $a[$i] > $m } print "$m $mi\n";
