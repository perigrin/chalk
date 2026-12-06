my $x = 1; print join(",", map { $x = undef; $_ // "u" } $x), "\n";
