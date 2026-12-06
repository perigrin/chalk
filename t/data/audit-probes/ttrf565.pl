my @x = (1, 2); my $g = sub { $x[1] = 9; $_[0] // "u" }; print $g->(@x), "\n";
