my $x = 1; my $rx = \$x; for ($$rx) { undef $x; print $_ // "u", "\n" }
