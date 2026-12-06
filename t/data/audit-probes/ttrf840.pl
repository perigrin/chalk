my $x = 1; my $g = sub { my $b = $_[0] // "u"; if ($x) { undef $x }; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
