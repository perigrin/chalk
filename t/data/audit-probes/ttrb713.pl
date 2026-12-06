my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } if ((scalar(($x, $y) = (7, 8, 9)))) { print "t" } print "|$x $y @a\n";
