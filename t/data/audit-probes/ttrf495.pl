my @x = (1, 2); my $g = sub { $x[0] = 9; $_[0] // "u" }; print $g->($x[0]), "\n";
