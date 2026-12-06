my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (values %h, c()) x 2; print "@t\n";
