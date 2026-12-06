my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my $g = sub { join(",", @_) }; print $g->($x, ((($x, $y) = (7, 8)) = (3, 4))), "|$x $y @a\n";
