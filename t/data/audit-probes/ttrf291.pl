my $x = 1; my $rx = \$x; for my $e ($x) { undef $$rx; print $e // "u", "\n" }
