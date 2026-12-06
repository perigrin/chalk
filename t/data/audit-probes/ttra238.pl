my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (@h{"a"}, c())[-1, 0]; print "@t\n";
