my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub set { $_[0] = "S" } set((($x, $y) = ($y, $x), $x)); print "|$x $y @a $h{k}\n";
