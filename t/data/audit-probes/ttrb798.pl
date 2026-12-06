my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my $g = sub { join(",", @_) }; print $g->($x, (substr($x, 0, 1) = "z")), "|$x $y @a\n";
