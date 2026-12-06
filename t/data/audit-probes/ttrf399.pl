my $x = 1; sub st { $_[0] = 9 } my $g = sub { my $b = $_[0] // "u"; st($x); $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
