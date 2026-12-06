our $x = 1; my $g = sub { my $b = $_[0] // "u"; local $x = 9; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
