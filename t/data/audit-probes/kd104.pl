my @a = (1 .. 4); for my $i (reverse 0 .. $#a) { splice @a, $i, 1 if $a[$i] % 2 } print "@a\n";
