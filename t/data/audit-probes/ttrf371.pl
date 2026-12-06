my $x = 1; sub st { $x = 9 } my $g = sub { my $b = $_[0] // "u"; st(); $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
