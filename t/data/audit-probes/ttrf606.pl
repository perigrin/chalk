my @x = (1, 2); my $g = sub { unshift @x, 0; my $v = shift; $v // "u" }; print $g->(@x), "\n";
