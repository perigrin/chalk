my $x = 1; my $g = sub { my $b = $_[0] // "u"; undef $x for 1; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
