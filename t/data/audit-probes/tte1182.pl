my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } print sprintf("%s|%s", $h{a}{b}, c()), "\n";
