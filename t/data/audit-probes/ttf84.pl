my $s = "aab"; my %p; while ($s =~ /(a)/g) { $p{pos($s)} = $1 } print join(",", sort keys %p), "\n";
