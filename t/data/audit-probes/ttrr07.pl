my @a = (5, 2, 9, 1, 7); for my $i (0 .. $#a) { for my $j (0 .. $#a - $i - 1) { @a[$j, $j + 1] = @a[$j + 1, $j] if $a[$j] > $a[$j + 1] } } print "@a\n";
