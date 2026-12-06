my $x = 1; print join(",", map { for my $e ($x) { $e = 9 }; $_ // "u" } $x), "\n";
