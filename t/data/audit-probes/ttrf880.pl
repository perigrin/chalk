my $x = 1; my $g = sub { $x = $x + 1 for 1 .. 3; $_[0] // "u" }; print $g->($x), "\n";
