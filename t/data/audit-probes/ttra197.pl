my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (%h, eval { c() }); print "@t\n";
