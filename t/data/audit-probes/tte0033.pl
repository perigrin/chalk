my $x = 1; my $g = sub { $x++; join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
