my $x = 1; my $y = 5; my @o; push @o, $x, (($x, $y) = ($y, $x)); print join(",", map { $_ // "u" } @o), "\n";
