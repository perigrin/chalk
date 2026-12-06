my $x = 1; sub st { undef $x } my $g = sub { my $b = $_[0] // "u"; st(); $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
