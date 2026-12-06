my $x = 1; my $g = sub { my $b = $_[0] // "u"; eval { $x = 9; die "d\n" }; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
