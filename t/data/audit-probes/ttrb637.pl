my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } print f($y, (($x, $y)[1, 0]), $y), "|$x $y @a\n";
