my $x = 1; my $rx = \$x; print join(",", map { undef $$rx; $_ // "u" } $x), "\n";
