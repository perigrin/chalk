my %h = (a => 1); sub c { $h{a} = 9; "c" } my ($p, @rest) = (values %h, c()); print "$p @rest\n";
