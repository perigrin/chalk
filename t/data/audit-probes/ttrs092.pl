my @a = (1, 2, 3); my @m = map { $_ *= 2 } (@a ? @a : ()); print "@a\n";
