my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } print f((push @a, 3), $x), "|$x $y @a\n";
