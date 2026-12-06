my $x = 1; my $y = 2; my $g = sub { my $b = $_[0] // "u"; ($x, $y) = ($y, $x); $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
