my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (%h, do { c() }); print "@t\n";
