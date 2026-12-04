my %h = (a => {b => 1}); my %k = (p => $h{a}{b}, q => ($h{a}{b} = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
