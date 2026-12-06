my $x = 1; my $rx = \$x; my $g = sub { $$rx = 9; my $v = shift; $v // "u" }; print $g->($x), "\n";
