my %h = (a => 1, b => 2); sub c { $h{a} = 9; "c" } print join(",", map { $_ // "u" } (delete $h{a}, c())[0, 1]), "\n";
