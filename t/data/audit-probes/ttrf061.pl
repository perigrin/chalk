my $x = 1; my $g = sub { $x++; $_[0] // "u" }; print $g->($x), "\n";
