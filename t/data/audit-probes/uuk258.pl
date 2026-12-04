my @x = (1, 2); my $i = 0; my @o; for my $e ($x[$i]) { $x[0] = 9; push @o, $e // "u" } print "@o\n";
