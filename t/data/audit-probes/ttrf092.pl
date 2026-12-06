my $x = "ab"; print join(",", map { chop $x; $_ // "u" } $x), "\n";
