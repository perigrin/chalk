my $s = ""; my @a = (1, 2, 3, 4); for my $i (0..$#a) { for my $j ($i + 1..$#a) { $s .= "$a[$i]$a[$j] " } } print "$s\n";
