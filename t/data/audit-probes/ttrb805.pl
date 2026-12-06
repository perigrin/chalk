my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub set { $_[0] = "S" } set((substr($x, 0, 1) = "z")); print "|$x $y @a $h{k}\n";
