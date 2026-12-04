my $x = "a1"; my %k = (p => ($x =~ /(\d)/), q => ($x = "b2")); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
