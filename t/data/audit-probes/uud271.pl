my $x = 1; my $z = 0; my @l = (($z or $x), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
