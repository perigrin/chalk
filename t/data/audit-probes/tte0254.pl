my @x = (1, 2); my $i = 0; my $g = sub { $x[0] = 9; join(",", map { $_ // "u" } @_) }; print $g->($x[$i]), "\n";
