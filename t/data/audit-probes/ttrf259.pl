my $x = "ab"; my $g = sub { my $b = $_[0] // "u"; pos($x) = 1; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
