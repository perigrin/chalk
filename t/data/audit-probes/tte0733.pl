"a" =~ /(a)/; my %k = (p => $1, q => ("b" =~ /(b)/)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
