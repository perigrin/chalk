my @x = (1, 2); my $g = sub { push @x, 3; $_[0] // "u" }; print $g->(@x), "\n";
