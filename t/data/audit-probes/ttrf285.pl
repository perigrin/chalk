my $x = 1; my $rx = \$x; my $g = sub { undef $$rx; $_[0] // "u" }; print $g->($x), "\n";
