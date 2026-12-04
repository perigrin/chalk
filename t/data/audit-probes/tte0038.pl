my $x = 1; my @o; push @o, $x, ($x .= "z"); print join(",", map { $_ // "u" } @o), "\n";
