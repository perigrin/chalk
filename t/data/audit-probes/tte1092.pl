my $x = "a"; my @o; push @o, $x, ($x x= 2); print join(",", map { $_ // "u" } @o), "\n";
