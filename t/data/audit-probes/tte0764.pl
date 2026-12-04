local $_ = 1; my $g = sub { $_ = 9; join(",", map { $_ // "u" } @_) }; print $g->($_), "\n";
