my %h = (a => 1); my %k = (p => (values %h), q => ($h{a} = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
