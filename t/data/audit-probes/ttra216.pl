my %h = (a => 1); sub c { $h{a} = 9; "c" } my @t = (0); unshift @t, @h{"a"}, c(); print "@t\n";
