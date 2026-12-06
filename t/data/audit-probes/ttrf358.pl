my $x = 1; print join(",", map { sub { $x = 9 }->(); $_ // "u" } $x), "\n";
