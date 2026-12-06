my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub r { return ($x, (scalar(($x, $y) = (7, 8, 9)))) } print join(",", r()), "|$x $y @a\n";
