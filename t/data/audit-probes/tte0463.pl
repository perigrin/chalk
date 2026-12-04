my $x = 1; my $z = 0; my @o; push @o, ($z ? 0 : $x), ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
