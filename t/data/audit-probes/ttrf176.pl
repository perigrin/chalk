my $x = "ab"; print join(",", map { substr($x, 0, 1) = "z"; $_ // "u" } $x), "\n";
