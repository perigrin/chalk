my %h = (a => 1); sub c { $h{a} = 9; "c" } print join(",", map { $_ // "u" } (@h{"a"}, c())[0, 1]), "\n";
