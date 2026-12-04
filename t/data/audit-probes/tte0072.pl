my $x = "ab"; my @o; push @o, $x, (chop($x)); print join(",", map { $_ // "u" } @o), "\n";
