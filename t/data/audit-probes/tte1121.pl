my $x = 0; my $g = sub { $x ||= 5; join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
