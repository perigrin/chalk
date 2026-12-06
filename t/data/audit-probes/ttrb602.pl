my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub r { return ($x, (($y, $x) = split(/,/, "7,8"))) } print join(",", r()), "|$x $y @a\n";
