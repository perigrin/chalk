my $x; my $u; my $g = sub { my $b = $_[0] // "u"; $x //= 9; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
