my @x = (1, 2); my $g = sub { unshift @x, 0; $_[0] // "u" }; print $g->(@x), "\n";
