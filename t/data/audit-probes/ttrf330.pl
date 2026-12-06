my $x = 1; print join(",", map { $_ = 9 for $x; $_ // "u" } $x), "\n";
