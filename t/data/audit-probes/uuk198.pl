my @x = (1, 2); my @o; for my $e (@x[0, 1]) { $x[0] = 9; push @o, $e // "u" } print "@o\n";
