my $x = 1; my $z; my @o; push @o, ($z // $x), ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
