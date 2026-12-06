my @x = (1, 2); my $g = sub { $_++ for @x; $_[0] // "u" }; print $g->($x[0]), "\n";
