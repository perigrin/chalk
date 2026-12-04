my ($x, $y) = (1, 2); my $g = sub { $y = 9; join(",", map { $_ // "u" } @_) }; print $g->(($x, $y)), "\n";
