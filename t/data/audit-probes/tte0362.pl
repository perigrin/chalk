my %h = (a => 1); sub c { $h{a} = 9; "c" } print join(",", map { $_ // "u" } ((values %h), c())[0, 1]), "\n";
