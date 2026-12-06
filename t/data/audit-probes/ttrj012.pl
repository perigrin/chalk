my @a = (1, 2, 3); my %s = map { $_ => 1 } reverse @a; print join(",", sort keys %s), "\n";
