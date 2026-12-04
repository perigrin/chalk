my $x = 1; my @o; push @o, $x, (undef($x)); print join(",", map { $_ // "u" } @o), "\n";
