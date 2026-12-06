my $x = 1; my $rx = \$x; print join(",", map { undef $x; $_ // "u" } $$rx), "\n";
