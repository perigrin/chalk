my %x = (k => 1); my $g = sub { my $b = $_[0] // "u"; $_++ for values %x; $b . "," . ($_[0] // "u") }; print $g->($x{k}), "\n";
