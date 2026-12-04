our @x = (1); my @o; for my $e ($x[0]) { $x[0] = 9; push @o, $e // "u" } print "@o\n";
