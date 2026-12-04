my $x = 1; my $y = 2; my $z = 1; my @o; for my $e (($z ? $x : $y)) { $x = 9; push @o, $e // "u" } print "@o\n";
