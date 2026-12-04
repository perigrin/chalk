my $r = [1, 2]; my $keep = $r; my $g = sub { $r = [7, 8]; join(",", map { $_ // "u" } @_) }; print $g->($r->@*), "\n";
