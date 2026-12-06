my $x = 1; my $rx = \$x; for ($x) { undef $$rx; print $_ // "u", "\n" }
