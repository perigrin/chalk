my $x = 1; my $z; my @l = (($z ||= $x), $z = 9); print join(",", map { $_ // "u" } @l), "\n";
