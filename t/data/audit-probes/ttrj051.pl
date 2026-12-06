my @x = (1, 2); my @l = map { push @x, 5 if @x < 4; $_ } @x; print "@l|@x\n";
