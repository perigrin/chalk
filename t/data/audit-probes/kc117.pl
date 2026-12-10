my @a = (1, 2, 3); @a = map { $_ * 2 } @a; @a = grep { $_ > 2 } @a; print "@a\n";
