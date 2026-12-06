my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } for my $e ($x, (substr($x, 0, 1) = "z")) { print "$e," } print "|$x $y @a\n";
