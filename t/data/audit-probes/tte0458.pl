my $d = {a => [1]}; my $g = sub { $d->{a}[0] = 9; join(",", map { $_ // "u" } @_) }; print $g->($d->{a}[0]), "\n";
