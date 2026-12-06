my @a = (1, 2, 3); my @m = map { $_ *= 2 } do { @a }; print "@a\n";
