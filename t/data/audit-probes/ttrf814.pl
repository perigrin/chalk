my $x = 1; my $g = sub { my $b = $_[0] // "u"; { local $_ = 5; $x = $_ }; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
