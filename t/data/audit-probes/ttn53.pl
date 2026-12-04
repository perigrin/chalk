my $x = 1; my $y = 2; my $g = sub { undef $x; undef $y; join ",", map { $_ // "u" } @_ }; print $g->($x, $y, 3), "\n";
