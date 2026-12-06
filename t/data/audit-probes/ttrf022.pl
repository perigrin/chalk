my $x = 1; print join(",", map { undef($x); $_ // "u" } $x), "\n";
