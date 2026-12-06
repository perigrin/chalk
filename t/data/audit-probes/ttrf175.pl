my $x = "ab"; my $g = sub { my $b = $_[0] // "u"; substr($x, 0, 1) = "z"; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
