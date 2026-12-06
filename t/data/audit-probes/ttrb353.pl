my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my $v = (($a[0], $a[1]) = ($a[1], $a[0])); print "$v|$x $y @a\n";
