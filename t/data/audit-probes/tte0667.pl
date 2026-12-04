my $x = "abc"; my @o; push @o, substr($x, 0, 1), ($x = "xyz"); print join(",", map { $_ // "u" } @o), "\n";
