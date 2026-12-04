my $x = 1; my $z = 0; my @l = (($z xor $x), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
