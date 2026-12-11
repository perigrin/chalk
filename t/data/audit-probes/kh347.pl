our @l = (1); { local *l = [5, 6]; push @l, 7; print "[@l]" } print "[@l]\n";
