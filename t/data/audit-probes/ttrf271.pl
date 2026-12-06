my $x = 1; my $rx = \$x; my $g = sub { $$rx = 9; $_[0] // "u" }; print $g->($x), "\n";
