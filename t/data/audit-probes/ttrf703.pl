my $x = [1, 2]; my $g = sub { my $b = $_[0] // "u"; undef $x->[0]; $b . "," . ($_[0] // "u") }; print $g->($x->[0]), "\n";
