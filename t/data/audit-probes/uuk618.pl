my $x = 1; my @o; for my $e (reverse($x, 2)) { $x = 9; push @o, $e // "u" } print "@o\n";
