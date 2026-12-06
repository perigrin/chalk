my $x = 1; my $g = sub { my $b = $_[0] // "u"; $x .= "a"; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
