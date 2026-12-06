my $x = 1; my $g = sub { my $b = $_[0] // "u"; my $i = 0; while ($i++ < 1) { undef $x }; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
