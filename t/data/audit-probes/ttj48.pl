my @a = (1, 2, 3, 4, 5, 6, 7); my @chunks; push @chunks, [splice(@a, 0, 3)] while @a; my @l = map { scalar @$_ } @chunks; my @w = map { join "", @$_ } @chunks; print "@l|@w\n";
