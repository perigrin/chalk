my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } print join(",", map { $_ // "u" } ($h{a}{b}, c())[0, 1]), "\n";
