my %h = (a => 1); sub c { $h{a} = 9; "c" } print join(",", sort(@h{"a"}, c())), "\n";
