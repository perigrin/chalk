my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my $v = (($x, $y) = ($y, $x), $x); print "$v|$x $y @a\n";
