my @x = (1, 2); my $i = 0; my $g = sub { $i = 1; join(",", map { $_ // "u" } @_) }; print $g->($x[$i]), "\n";
