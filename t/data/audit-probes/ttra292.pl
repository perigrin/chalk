my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (values %h, scalar(c())); print "@t\n";
