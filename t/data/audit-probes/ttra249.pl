my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (@h{"a"}, map { c() } 1); print "@t\n";
