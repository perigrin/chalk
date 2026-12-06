my $x = "a\n"; my $g = sub { my $b = $_[0] // "u"; chomp $x; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
