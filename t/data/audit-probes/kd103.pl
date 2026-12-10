my @q = (1 .. 6); my @o; while (@q) { my @g = splice @q, 0, 4; push @o, scalar @g } print "@o\n";
