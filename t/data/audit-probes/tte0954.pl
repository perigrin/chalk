my %h = (a => 1, b => 2); my %k = (p => delete $h{a}, q => ($h{a} = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
