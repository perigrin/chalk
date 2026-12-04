my $x = "ab"; my @o; push @o, lc($x), ($x = "CD"); print join(",", map { $_ // "u" } @o), "\n";
