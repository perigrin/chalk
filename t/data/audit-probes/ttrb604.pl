my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my @l; push @l, $x, (($y, $x) = split(/,/, "7,8")); print "@l|$x $y @a\n";
