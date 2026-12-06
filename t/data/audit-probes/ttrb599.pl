my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } print f($a[0], (($y, $x) = split(/,/, "7,8")), $a[1]), "|$x $y @a\n";
