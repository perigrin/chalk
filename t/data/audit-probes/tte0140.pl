our $x = 1; my @o; push @o, $main::x, ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
