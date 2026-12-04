my $x = 1; my $r = \$x; my $g = sub { $$r = 9; join(",", map { $_ // "u" } @_) }; print $g->($x), "\n";
