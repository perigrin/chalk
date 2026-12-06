my $x = "ab"; print join(",", map { pos($x) = 1; $_ // "u" } $x), "\n";
