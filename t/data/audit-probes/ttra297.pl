my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (values %h, (1 ? c() : 0)); print "@t\n";
