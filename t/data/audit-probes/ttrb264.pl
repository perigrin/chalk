my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub r { return ($x, ((my $z, $x) = (3, 4))) } print join(",", r()), "|$x $y @a\n";
