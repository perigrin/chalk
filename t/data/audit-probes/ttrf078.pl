my $x = 1; print join(",", map { $x .= "a"; $_ // "u" } $x), "\n";
