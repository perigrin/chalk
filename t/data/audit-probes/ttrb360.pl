my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } print f($y, (@a[0, 1] = (7, 8)), $y), "|$x $y @a\n";
