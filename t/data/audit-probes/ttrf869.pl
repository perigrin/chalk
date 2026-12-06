my $x = 1; print join(",", map { my $i = 0; while ($i++ < 1) { undef $x }; $_ // "u" } $x), "\n";
