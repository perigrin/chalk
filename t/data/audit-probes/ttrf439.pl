our $x = 1; my $g = sub { local $x = 9; $_[0] // "u" }; print $g->($x), "\n";
