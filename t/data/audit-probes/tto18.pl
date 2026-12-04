my $x = 1; my $g = sub { local $_; undef $x; join "", map { defined ? "d" : "u" } @_ }; print $g->($x, 2), "\n";
