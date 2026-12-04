my @x = (1, 2); my $g = sub { $x[0] = 9; join(",", map { $_ // "u" } @_) }; print $g->((grep { 1 } @x)), "\n";
