my $r = [1, 2]; my $g = sub { $r->[0] = 9; join(",", map { $_ // "u" } @_) }; print $g->($r->[0]), "\n";
