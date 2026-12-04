my $r = {a => 1}; my $g = sub { $r->{a} = 9; join(",", map { $_ // "u" } @_) }; print $g->($r->{a}), "\n";
