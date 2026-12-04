our @x = (1); my @o; for my $e (@x) { $x[0] = 9; push @o, $e // "u" } print "@o\n";
