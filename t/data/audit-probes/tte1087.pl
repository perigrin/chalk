my $x = 1; sub w { $_[0] = 9 } my $g = sub { w($x); join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
