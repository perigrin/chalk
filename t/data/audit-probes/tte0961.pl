my %h = (a => 1, b => 2); sub c { $h{a} = 9; "c" } print sprintf("%s|%s", delete $h{a}, c()), "\n";
