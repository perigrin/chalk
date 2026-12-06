my @a = (1, 2, 3); my $c = 1; my @m = map { $_ *= 2 } $c ? @a : (); print "@a\n";
