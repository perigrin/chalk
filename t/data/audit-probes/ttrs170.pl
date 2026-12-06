my %h = (a => 1); sub c { $h{a} = 9; "c" } my @l = (c(), values %h); print "@l\n";
