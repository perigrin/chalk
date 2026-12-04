my $d = {a => [1]}; my %k = (p => $d->{a}[0], q => ($d->{a}[0] = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
