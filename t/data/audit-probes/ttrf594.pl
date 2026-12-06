my @x = (1, 2); my $g = sub { push @x, 3; my $v = shift; $v // "u" }; print $g->(@x), "\n";
