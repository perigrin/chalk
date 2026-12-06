my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (0); unshift @t, values %h, c(); print "@t\n";
