my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (0); splice(@t, 1, 0, values %h, c()); print "@t\n";
