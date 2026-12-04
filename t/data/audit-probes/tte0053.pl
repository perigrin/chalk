my $x = "ab"; my %k = (p => $x, q => ($x =~ s/a/Q/)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
