my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (@h{"a"}, c()) x 2; print "@t\n";
