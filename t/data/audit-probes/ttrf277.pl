my $x = 1; my $rx = \$x; for my $e ($x) { $$rx = 9; print $e // "u", "\n" }
