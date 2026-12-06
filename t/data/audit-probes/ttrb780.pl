my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub r { return ($x, (($x = 7) =~ s/7/8/r)) } print join(",", r()), "|$x $y @a\n";
