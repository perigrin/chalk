my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub r { return ($x, (($x += 1) *= 2)) } print join(",", r()), "|$x $y @a\n";
