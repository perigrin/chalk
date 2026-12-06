my %x = (a => 1); my @l = map { $x{a} = 9; $_ } values %x; print "@l\n";
