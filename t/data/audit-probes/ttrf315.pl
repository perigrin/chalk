my $x = 1; my $g = sub { my $b = $_[0] // "u"; for my $e ($x) { $e = 9 }; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
