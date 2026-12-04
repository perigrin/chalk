my @x = (1, 2); my $i = 0; my @o; for my $e ($x[$i]) { $i = 1; push @o, $e // "u" } print "@o\n";
