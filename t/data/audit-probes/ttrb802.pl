my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my @l; push @l, $x, (substr($x, 0, 1) = "z"); print "@l|$x $y @a\n";
