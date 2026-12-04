my $r = [1, 2]; my $g = sub { $r->[1] = 9; join(",", map { $_ // "u" } @_) }; print $g->(@$r), "\n";
