my $x = 1; sub w { $_[0] = 9 } my @o; push @o, $x, (w($x)); print join(",", map { $_ // "u" } @o), "\n";
