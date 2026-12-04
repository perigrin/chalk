my @x = (1, 2); my @o; push @o, $#x, (push(@x, 9)); print join(",", map { $_ // "u" } @o), "\n";
