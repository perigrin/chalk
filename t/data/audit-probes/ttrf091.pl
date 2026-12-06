my $x = "ab"; my $g = sub { my $b = $_[0] // "u"; chop $x; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
