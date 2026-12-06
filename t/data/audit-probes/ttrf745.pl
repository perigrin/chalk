my $x = [1, 2]; print join(",", map { undef $x; $_ // "u" } $x), "\n";
