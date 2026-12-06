my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t; push @t, @h{"a"}, c(); print "@t\n";
