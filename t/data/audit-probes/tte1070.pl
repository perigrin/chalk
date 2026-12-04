my $x = 1; my $g = sub { do { $_ = 9 for $x; 0 }; join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
