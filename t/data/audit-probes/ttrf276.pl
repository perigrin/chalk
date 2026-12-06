my $x = 1; my $rx = \$x; for ($x) { $$rx = 9; print $_ // "u", "\n" }
