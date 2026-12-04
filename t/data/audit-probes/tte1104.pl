my $x = "a"; my $g = sub { $x x= 2; join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
