my @x = (1, 2); my $g = sub { my $b = $_[0] // "u"; push @x, 3; $b . "," . ($_[0] // "u") }; print $g->(@x), "\n";
