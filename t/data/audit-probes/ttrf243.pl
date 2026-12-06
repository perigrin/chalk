my $x = 1; my $g = sub { $x **= 2; $x <<= 1; $_[0] // "u" }; print $g->($x), "\n";
