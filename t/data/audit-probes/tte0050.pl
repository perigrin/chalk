my $x = 1; my $g = sub { $x .= "z"; join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
