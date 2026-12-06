my $x = 1; my $rx = \$x; for my $e ($$rx) { undef $x; print $e // "u", "\n" }
