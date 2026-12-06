our $x = 1; my $g = sub { local $x; $_[0] // "u" }; print $g->($x), "\n";
