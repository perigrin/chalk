my $x = 1; my $y = 5; my $g = sub { ($x, $y) = ($y, $x); join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
