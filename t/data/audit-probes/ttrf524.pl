my @x = (1, 2); my $g = sub { $_++ for @x; my $v = shift; $v // "u" }; print $g->($x[0]), "\n";
