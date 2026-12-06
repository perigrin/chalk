my $x = 1; my $g = sub { my $b = $_[0] // "u"; $x = $x + 1 for 1 .. 3; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
