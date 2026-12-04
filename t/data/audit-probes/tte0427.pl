my $r = {a => 1}; my %k = (p => $r->{a}, q => ($r->{a} = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
