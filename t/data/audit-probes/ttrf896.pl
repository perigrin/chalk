my $x = 1; my $g = sub { my $b = $_[0] // "u"; undef $x if @_ > 0; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";
