my @x = (3, 1, 2); my $g = sub { $x[1] = 9; join(",", map { $_ // "u" } @_) }; print $g->((sort { $a <=> $b } @x)), "\n";
