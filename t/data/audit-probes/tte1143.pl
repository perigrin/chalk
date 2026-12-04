my $x = 1; my @q = (\$x); my @o; push @o, ${$q[0]}, ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
