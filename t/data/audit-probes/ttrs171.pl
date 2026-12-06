my %h = (a => 1); sub c { $h{b} = 9; "c" } my @l = (c(), sort keys %h); print "@l\n";
