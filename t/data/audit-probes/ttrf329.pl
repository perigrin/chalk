my $x = 1; my $g = sub { my $b = $_[0] // "u"; $_ = 9 for $x; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
