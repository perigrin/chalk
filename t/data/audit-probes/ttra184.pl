my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = map { $_ } (%h, c()); print "@t\n";
