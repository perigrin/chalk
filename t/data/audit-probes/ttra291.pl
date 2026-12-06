my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (1 ? (values %h, c()) : ()); print "@t\n";
