my @x = (1, 2); my @o; for my $e ($x[1]) { splice(@x, 0, 0, 7); push @o, $e // "u" } print "@o\n";
