my $r = [1, 2]; my $keep = $r; my %k = (p => $r->@*, q => ($r = [7, 8])); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
