my %x = (k => "a"); my @l = (($x{k} =~ s/z/b/r), ($x{k} = 9)); print "@l\n";
