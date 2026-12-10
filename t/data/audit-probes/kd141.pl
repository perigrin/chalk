my @a = (1, 2, 3); my @o; while (my ($i, $v) = each @a) { $a[$i] = $v * 2; push @o, $i } print "@a @o\n";
