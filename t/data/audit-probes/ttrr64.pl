my @a = (-2, 1, -3, 4, -1, 2, 1, -5, 4); my ($cur, $best) = ($a[0], $a[0]); for my $x (@a[1 .. $#a]) { $cur = $cur + $x > $x ? $cur + $x : $x; $best = $cur if $cur > $best } print "$best\n";
