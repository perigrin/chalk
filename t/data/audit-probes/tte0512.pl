my $x = 1; my $z; my %k = (p => ($z // $x), q => ($x = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
