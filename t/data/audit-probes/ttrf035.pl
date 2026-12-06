my $x = 1; my $g = sub { my $b = $_[0] // "u"; $x = undef; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
