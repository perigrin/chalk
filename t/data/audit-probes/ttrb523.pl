my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub r { return ($x, (($x, $y) = ($x + 1, $y + 1))) } print join(",", r()), "|$x $y @a\n";
