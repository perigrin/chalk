my $x = "ab"; my $g = sub { chop($x); join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
