my $x = 1; my $rx = \$x; my $g = sub { my $b = $_[0] // "u"; undef $$rx; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
