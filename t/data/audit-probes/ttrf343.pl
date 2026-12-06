my $x = 1; my $g = sub { my $b = $_[0] // "u"; my $q = \$x; $$q = 9; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
