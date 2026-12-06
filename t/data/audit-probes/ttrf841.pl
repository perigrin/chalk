my $x = 1; print join(",", map { if ($x) { undef $x }; $_ // "u" } $x), "\n";
