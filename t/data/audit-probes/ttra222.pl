my %h = (a => 1); sub c { $h{a} = 9; "c" } print join(",", reverse(@h{"a"}, c())), "\n";
