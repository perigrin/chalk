my $x = 1; my $rx = \$x; print join(",", map { $$rx = 9; $_ // "u" } $x), "\n";
