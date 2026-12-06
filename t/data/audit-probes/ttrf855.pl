my $x = 1; print join(",", map { undef $x for 1; $_ // "u" } $x), "\n";
