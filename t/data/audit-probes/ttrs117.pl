my %x = (k => 1); my @l = map { $x{k} = 9; $_ } $x{k}; print "@l\n";
