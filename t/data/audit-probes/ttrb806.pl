my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub setl { $_[-1] = "S" } setl((substr($x, 0, 1) = "z")); print "|$x $y @a $h{k}\n";
