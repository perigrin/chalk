my @a = (1, 2, 3); my $n = 0; while (my ($i, $v) = each @a) { $a[$i] = $v * 2; $n++ } print "@a $n\n";
