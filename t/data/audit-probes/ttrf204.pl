my $x = 1; print join(",", map { $x ||= 9; $x &&= 8; $_ // "u" } $x), "\n";
